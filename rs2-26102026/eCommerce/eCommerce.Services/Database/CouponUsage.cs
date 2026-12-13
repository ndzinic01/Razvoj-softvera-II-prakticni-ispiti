using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace eCommerce.Services.Database
{
    public class CouponUsage
    {
        [Key]
        public int Id { get; set; }
        
        public int CouponId { get; set; }
        
        [ForeignKey("CouponId")]
        public Coupon Coupon { get; set; } = null!;

        public int UserId { get; set; }

        [ForeignKey("UserId")]
        public User User { get; set; } = null!;
        public DateTime UsageDate { get; set; }

        [Column(TypeName = "decimal(18,2)")]
        public decimal DiscountAmount { get; set; }

    }
} 