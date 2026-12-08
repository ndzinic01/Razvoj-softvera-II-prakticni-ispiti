namespace eCommerce.Model.Requests;

public class ProductReviewInsertRequest
{
    public int ProductId { get; set; }
    public int UserId { get; set; }
    public int Rating { get; set; }
    public string Comment { get; set; } = string.Empty;
}
