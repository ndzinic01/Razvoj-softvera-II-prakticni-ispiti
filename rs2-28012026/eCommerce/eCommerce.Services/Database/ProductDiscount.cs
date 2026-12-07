using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace eCommerce.Services.Database
{
    public class ProductDiscount
    {
        [Key]
        public int Id { get; set; }       
        public DateTime FromDate { get; set; } 
        public DateTime ToDate { get; set; } 
        [Required]
        [Column(TypeName = "decimal(18,2)")]
        public decimal Discount { get; set; }
        public int ProductId { get; set; }        
        [ForeignKey("ProductId")]
        public Product Product { get; set; } = null!;
    }
} 