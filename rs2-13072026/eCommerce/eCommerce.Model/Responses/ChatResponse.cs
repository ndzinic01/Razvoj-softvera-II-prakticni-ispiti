using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.Responses
{
    public class ChatResponse
    {
        public int Id { get; set; }
        public string Name { get; set; } = string.Empty;
        public DateTime CreatedAt { get; set; }
        public UserResponse OtherUser { get; set; } = null!;
        public ChatMessageResponse? LastMessage { get; set; } 
    }
}
