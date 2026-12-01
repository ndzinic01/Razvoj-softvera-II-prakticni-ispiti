using eCommerce.Model.Exceptions;
using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Services.Database;
using FluentValidation;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;


namespace eCommerce.Services
{
    public class ChatMessageService : IChatMessageService
    {
        private readonly ECommerceDbContext _context;
        private readonly IValidator<ChatMessageInsertRequest> _insertValidator;
        private readonly IAuthenticatedUserAccessor _authenticatedUserAccessor;

        public ChatMessageService(ECommerceDbContext context,
            IValidator<ChatMessageInsertRequest> insertValidator,
            IAuthenticatedUserAccessor authenticatedUserAccessor)
        {
            _context = context;
            _insertValidator = insertValidator;
            _authenticatedUserAccessor = authenticatedUserAccessor;
        }

        public async Task<ChatMessageResponse> SendAsync(ChatMessageInsertRequest request)
        {
            var result = _insertValidator.Validate(request);
            if (!result.IsValid)
            {
                throw new ValidationException(result.Errors);
            }

            var currentUserId = _authenticatedUserAccessor.GetUserId() ??
                throw new InvalidOperationException("User Id claim is missing.");

            var isParticipating = await _context.Chats
                .AnyAsync(c => c.Id == request.ChatId &&
                c.Users.Any(u => u.Id == currentUserId));

            if (!isParticipating)
            {
                throw new ClinetException("You are not participating in this chat.");
            }

            var newMessage = new ChatMessage
            {
                Message = request.Message,
                CreatedAt = DateTime.UtcNow,
                UserId = currentUserId,
                ChatId = request.ChatId,
            };
            _context.ChatMessages.Add(newMessage);
            await _context.SaveChangesAsync();

            return new ChatMessageResponse
            {
                Id = newMessage.Id,
                Message = newMessage.Message,
                CreatedAt = DateTime.UtcNow,
                UserId = currentUserId,
                ChatId = request.ChatId,
            };

        }

        public async Task<IReadOnlyList<ChatMessageResponse>> GetByChatAsync(int chatId)
        {
            var currentUserId = _authenticatedUserAccessor.GetUserId() ??
               throw new InvalidOperationException("User Id claim is missing.");

            var isParticipating = await _context.Chats
               .AnyAsync(c => c.Id == chatId &&
               c.Users.Any(u => u.Id == currentUserId));

            if (!isParticipating)
            {
                throw new ClinetException("You are not participating in this chat or chat was not found.");
            }

            var messages = await _context.ChatMessages
                .AsNoTracking()
                .Where(c => c.ChatId == chatId)
                .OrderBy(c => c.CreatedAt)
                .Select(c => new ChatMessageResponse
                {
                    Id = c.Id,
                    Message = c.Message,
                    CreatedAt = DateTime.UtcNow,
                    UserId = c.UserId,
                    ChatId = c.ChatId
                }).ToListAsync();

            return messages;
        }
        public async Task DeleteAsync(int id)
        {
            var currentUserId = _authenticatedUserAccessor.GetUserId() ??
               throw new InvalidOperationException("User Id claim is missing.");

            var message = await _context.ChatMessages
                .FirstOrDefaultAsync(m => m.Id == id &&
                m.UserId == currentUserId);

            if (message == null)
            {
                throw new KeyNotFoundException("Chat message not found.");
            }

            _context.ChatMessages.Remove(message);
            await _context.SaveChangesAsync();
        }
    }
}
