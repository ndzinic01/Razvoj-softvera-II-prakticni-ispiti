using eCommerce.Model.Requests;
using FluentValidation;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services.Validators
{
    public class ProductDiscountInsertValidator : AbstractValidator<ProductDiscountInsertRequest>
    {
        public ProductDiscountInsertValidator()
        {
            RuleFor(x => x.FromDate)
            .NotEmpty()
            .WithMessage("FromDate is required.");

            RuleFor(x => x.ToDate)
                .GreaterThan(x => x.FromDate);

            RuleFor(x => x.Discount)
                .GreaterThanOrEqualTo(0)
                .LessThanOrEqualTo(100);

            RuleFor(x => x.ProductId)
                .GreaterThan(0).WithMessage("ProductId is required and must be greater than 0.");
        }
    }
}
