using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.Requests
{
    public class ChatMessageInsertRequest
    {
        public string Message { get; set; } = string.Empty;
        public int ChatId { get; set; }
    }
}
