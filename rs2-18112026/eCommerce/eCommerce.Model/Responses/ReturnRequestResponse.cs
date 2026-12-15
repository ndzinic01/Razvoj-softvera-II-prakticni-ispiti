using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;


namespace eCommerce.Model.Responses
{
    public class ReturnRequestResponse
    {
        public int Id { get; set; }
        public int OrderItemId { get; set; }
        public int UserId { get; set; }

        public string ProductName { get; set; } = string.Empty;
        public string OrderNumber { get; set; } = string.Empty;
        public int OrderedQuantity { get; set; }

        public decimal RefundAmount { get; set; }
        public int Quantity { get; set; }
        public string Reason { get; set; } = string.Empty;
        public DateTime ReturnDate { get; set; }
        public int Status { get; set; } 

    }
}
