using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.SearchObjects
{
    public class ReturnRequestSearch : BaseSearchObject
    {
        public int? OrderItemId { get; set; }
        public int? UserId { get; set; }
    }
}
