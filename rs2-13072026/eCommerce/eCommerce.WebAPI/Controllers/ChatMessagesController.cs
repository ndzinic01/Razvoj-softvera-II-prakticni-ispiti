using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace eCommerce.WebAPI.Controllers;

[ApiController]
[Route("[controller]")]
[Authorize]
public class ChatMessagesController : ControllerBase
{
    private readonly IChatMessageService _chatMessageService;
    public ChatMessagesController(IChatMessageService chatMessageService) 
    {
        _chatMessageService = chatMessageService;
    }

    [HttpGet("ByChat/{chatId}")]
    public async Task<ActionResult<IReadOnlyList<ChatResponse>>> Get([FromRoute] int chatId)
    {
        var chat = await _chatMessageService.GetByChatAsync(chatId);
        return Ok(chat);
    }

    [HttpPost]
    public async Task<ActionResult<ChatResponse>> Send([FromBody] ChatMessageInsertRequest request)
    {
        var chat = await _chatMessageService.SendAsync(request);
        return Ok(chat);
    }

    [HttpDelete("{id}")]
    public async Task<IActionResult> Delete(int id)
    {
        await _chatMessageService.DeleteAsync(id);
        return NoContent();
    }
}