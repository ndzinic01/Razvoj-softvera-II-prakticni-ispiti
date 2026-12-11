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

            RuleFor(x => x.ProductId)
               .GreaterThan(0).WithMessage("ProductId is required and must be greater then 0.");

            RuleFor(x => x.Discount)
                .GreaterThan(0)
                .LessThanOrEqualTo(100).WithMessage("Discount must be between 0 and 100.");

            RuleFor(x => x.FromDate)
                .NotEmpty().WithMessage("From date is required.")
                .LessThan(x => x.ToDate);

            RuleFor(x => x.ToDate)
                .NotEmpty().WithMessage("To date is required.")
                .GreaterThan(x => x.FromDate);
        }
    }
}
