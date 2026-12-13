using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace eCommerce.Services.Database
{
    public class Coupon
    {
        [Key]
        public int Id { get; set; }
        
        [Required]
        public string Code { get; set; } = string.Empty;
        public string Description { get; set; } = string.Empty;

        [Column(TypeName = "decimal(5,2)")]
        public decimal DiscountPercentage { get; set; }
        public DateTime FromDate { get; set; }
        public DateTime ToDate { get; set; }
        public int MaxUsage { get; set; }
        public bool IsActive { get; set; }
        public ICollection<CouponUsage> CouponUsages { get; set; } = new List<CouponUsage>();

    }
} 