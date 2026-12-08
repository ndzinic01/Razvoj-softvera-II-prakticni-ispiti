namespace eCommerce.Model.Requests;

public class ProductReviewUpdateRequest
{
    public int Id { get; set; }
    public int Rating { get; set; }
    public string Comment { get; set; } = string.Empty;
}
