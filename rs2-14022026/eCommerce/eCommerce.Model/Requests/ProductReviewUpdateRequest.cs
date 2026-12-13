namespace eCommerce.Model.Requests;

public class ProductReviewUpdateRequest
{
    public int Id { get; set; }
    public int ProductId { get; set; }
    public int UserId { get; set; }
    public DateTime CreatedAt { get; set; }
    public int Rating { get; set; }
    public string Comment { get; set; } = string.Empty;

}
