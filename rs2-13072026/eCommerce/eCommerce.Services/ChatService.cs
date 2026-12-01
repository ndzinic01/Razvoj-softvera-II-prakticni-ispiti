using eCommerce.Model.Exceptions;
using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Services.Database;
using FluentValidation;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace eCommerce.Services
{
    public class ChatService : IChatService
    {
        private readonly ECommerceDbContext _context;
        private readonly IValidator<ChatInsertRequest> _insertValidator;
        private readonly IMapper _mapper;
        private readonly IAuthenticatedUserAccessor _authenticatedUserAccessor;

        public ChatService (ECommerceDbContext context,
            IValidator<ChatInsertRequest> insertValidator,
            IMapper mapper,
            IAuthenticatedUserAccessor authenticatedUserAccessor)
        {
            _context = context;
            _insertValidator = insertValidator;
            _mapper = mapper;
            _authenticatedUserAccessor = authenticatedUserAccessor;
        }

        public async Task<ChatResponse> CreateAsync (ChatInsertRequest request)
        {
            var result = _insertValidator.Validate (request);
            if (!result.IsValid)
            {
                throw new ValidationException(result.Errors);
            }

            var currentUserId = _authenticatedUserAccessor.GetUserId() ??
                throw new InvalidOperationException("User Id claim is missing.");

            if(currentUserId == request.OtherUserId)
            {
                throw new ClinetException("You cannot create a chat with yourself.");
            }
            var otherUser = await _context.Users
                .FirstOrDefaultAsync(u => u.Id == request.OtherUserId);

            if (otherUser == null) {
                throw new ClinetException("Selected user was not found.");
            }
            var existingChat = await _context.Chats
                .AnyAsync(c => 
                c.Users.Any(u => u.Id == currentUserId) &&
                c.Users.Any(u => u.Id == request.OtherUserId));

            if (existingChat)
            {
                throw new ClinetException("Chat with this user already exist.");
            }

            var currentUser = await _context.Users.FirstOrDefaultAsync(u => u.Id == currentUserId);

            if (currentUser == null)
            {
                throw new InvalidOperationException("User claim is missing.");
            }

            var newChat = new Chat
            {
                Name = request.Name,
                CreatedAt = DateTime.UtcNow,
                Users = new List<User> { currentUser, otherUser }
            };

            _context.Chats.Add(newChat);
            await _context.SaveChangesAsync();

            var response = await _context.Chats
                .AsNoTracking()
                .Include(c => c.Users)
                .Include(c => c.ChatMessages)
                .FirstAsync(c => c.Id == newChat.Id);

            return MapToChatResponse(response, currentUserId);
                
        }

        public async Task<IReadOnlyList<ChatResponse>> GetMyChatsAsync()
        {
            var currentUserId = _authenticatedUserAccessor.GetUserId()
                ?? throw new InvalidOperationException("User id claim is missing.");

            var chats = await _context.Chats
                .AsNoTracking()
                .Where(c => c.Users.Any(u => u.Id == currentUserId))
                .Include(c => c.Users)
                .Include(c => c.ChatMessages)
                .OrderByDescending(c => c.ChatMessages
                .Select(m => (DateTime?)m.CreatedAt)
                .Max() ?? c.CreatedAt)
                .ToListAsync();

            return chats
                .Select(chat => MapToChatResponse(chat, currentUserId))
                .ToList();

        }
        private ChatResponse MapToChatResponse(Chat chat,  int userId)
        {
            var otherUser = chat.Users.First(u => u.Id != userId);

            if(otherUser == null)
            {
                throw new ClinetException("Other user cannot be found.");
            }

            var lastMessage = chat.ChatMessages
                .OrderByDescending(c => c.CreatedAt)
                .FirstOrDefault();

            return new ChatResponse
            {
                Id = chat.Id,
                Name = chat.Name,
                CreatedAt = chat.CreatedAt,
                OtherUser = _mapper.Map<UserResponse>(otherUser),
                LastMessage = lastMessage == null
                ? null
                : new ChatMessageResponse
                {
                    Id = lastMessage.Id,
                    Message = lastMessage.Message,
                    CreatedAt = lastMessage.CreatedAt,
                    UserId = lastMessage.UserId,
                    ChatId = lastMessage.ChatId
                }
            };
        }
    }
}
