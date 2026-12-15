using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace eCommerce.Services.Database
{
    public class ReturnRequest
    {
        [Key]
        public int Id { get; set; }
        public int OrderItemId { get; set; }

        [ForeignKey("OrderItemId")]
        public OrderItem OrderItem { get; set; } = null!;

        public int UserId { get; set; }

        [ForeignKey("UserId")]
         public User User { get; set; } = null!;
        public int Quantity { get; set; }

        [Required]
        [MinLength(10)]
        public string Reason { get; set; } = string.Empty;
        
        public DateTime ReturnDate { get; set; } = DateTime.UtcNow;
        public ReturnStatus Status { get; set; } = ReturnStatus.Pending;
        
    }
    public enum ReturnStatus
    {
        Pending,
        Approved,
        Rejected
    }
} 