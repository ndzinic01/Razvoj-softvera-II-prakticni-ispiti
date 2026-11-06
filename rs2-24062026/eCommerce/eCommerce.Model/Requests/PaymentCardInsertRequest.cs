using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.Requests
{
    public class PaymentCardInsertRequest
    {

        public string CardNumber { get; set; } = null!;
        public string CVC { get; set; } = null!;
        public DateTime ExpirationDate { get; set; }
        public decimal Balance { get; set; }
        public int UserId { get; set; }
    }
}
