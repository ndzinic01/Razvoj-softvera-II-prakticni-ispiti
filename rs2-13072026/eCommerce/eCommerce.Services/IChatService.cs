using eCommerce.Model.Requests;
using eCommerce.Model.Responses;

namespace eCommerce.Services
{
    public interface IChatService 
    {
        Task<ChatResponse> CreateAsync(ChatInsertRequest request);
        Task<IReadOnlyList<ChatResponse>> GetMyChatsAsync();
    }
}
