using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace eCommerce.Services.Database
{
    public class PaymentCard
    {
        [Key]
        public int Id { get; set; }
        public string CardNumber { get; set; } = null!;
        public string CVC { get; set; } = null!;
        public DateTime ExpirationDate { get; set; }

        [Required]
        [Column(TypeName = "decimal(18,2)")]
        public decimal Balance { get; set; }

        public int UserId { get; set; }
        
        [ForeignKey("UserId")]
        public User User { get; set; } = null!;
    }
} 