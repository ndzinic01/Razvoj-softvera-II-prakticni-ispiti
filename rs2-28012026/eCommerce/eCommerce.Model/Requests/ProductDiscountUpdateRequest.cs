using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.Requests
{
    public class ProductDiscountUpdateRequest
    {
        public int Id { get; set; }
        public DateTime FromDate { get; set; } 
        public DateTime ToDate { get; set; } 
        public decimal Discount { get; set; }
        public int ProductId { get; set; }

    }
}