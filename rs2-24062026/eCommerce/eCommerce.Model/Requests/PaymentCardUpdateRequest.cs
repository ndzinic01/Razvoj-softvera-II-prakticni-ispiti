using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.Requests
{
    public class PaymentCardUpdateRequest
    {
        public int Id { get; set; }
        public string CardNumber { get; set; } = null!;
        public string CVC { get; set; } = null!;
        public DateTime ExpirationDate { get; set; }
        public decimal Balance { get; set; }
        public int UserId { get; set; }
    }
}
