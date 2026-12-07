using eCommerce.Model.Requests;
using FluentValidation;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services.Validators
{
    public class ProductDiscountUpdateValidator : AbstractValidator<ProductDiscountUpdateRequest>
    {
        public ProductDiscountUpdateValidator()
        {
            RuleFor(x => x.Id)
                .GreaterThan(0).WithMessage("Id is required and must be greater than 0.");

            RuleFor(x => x.FromDate)
             .NotEmpty()
             .WithMessage("FromDate is required.");

            RuleFor(x => x.ToDate)
                .GreaterThan(x => x.FromDate);

            RuleFor(x => x.Discount)
                .GreaterThan(0)
                .LessThanOrEqualTo(100);

            RuleFor(x => x.ProductId)
                .GreaterThan(0).WithMessage("ProductId is required and must be greater than 0.");
        }
    }
}
