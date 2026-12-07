using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.Requests
{
    public class ProductDiscountInsertRequest
    {
        public DateTime FromDate { get; set; } 
        public DateTime ToDate { get; set; } 
        public decimal Discount { get; set; }
        public int ProductId { get; set; }
        
    }
}
