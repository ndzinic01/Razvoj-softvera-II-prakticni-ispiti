using eCommerce.Model.Requests;
using FluentValidation;

namespace eCommerce.Services.Validators;

public class ProductReviewInsertValidator : AbstractValidator<ProductReviewInsertRequest>
{
    public ProductReviewInsertValidator()
    {
        RuleFor(x => x.UserId).GreaterThan(0);
        RuleFor(x => x.ProductId).GreaterThan(0);
        RuleFor(x => x.Rating).InclusiveBetween(1, 5);
        RuleFor(x => x.Comment)
        .Must(comment => !string.IsNullOrWhiteSpace(comment))
        .WithMessage("Comment is required.")
        .MaximumLength(1000);
    }
}
