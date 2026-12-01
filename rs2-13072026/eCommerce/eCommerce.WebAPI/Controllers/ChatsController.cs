using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace eCommerce.WebAPI.Controllers;

[ApiController]
[Route("[controller]")]
[Authorize]
public class ChatsController : ControllerBase
{
    private readonly IChatService _chatService;
    public ChatsController(IChatService chatService) 
    {
        _chatService = chatService;
    }

    [HttpGet]
    public async Task<ActionResult<IReadOnlyList<ChatResponse>>> Get()
    {
        var chat = await _chatService.GetMyChatsAsync();
        return Ok(chat);
    }

    [HttpPost]
    public async Task<ActionResult<ChatResponse>> Create([FromBody] ChatInsertRequest request)
    {
        var chat = await _chatService.CreateAsync(request);
        return Ok(chat);
    }
}