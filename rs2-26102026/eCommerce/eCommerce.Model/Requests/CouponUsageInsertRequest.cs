using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.Requests
{
    public class CouponUsageInsertRequest
    {
        public int CouponId { get; set; }
        public int UserId { get; set; }
        public int OrderId { get; set; }

    }
}
