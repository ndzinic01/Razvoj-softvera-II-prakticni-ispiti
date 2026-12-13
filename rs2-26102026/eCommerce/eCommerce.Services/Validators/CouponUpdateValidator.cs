using eCommerce.Model.Requests;
using FluentValidation;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services.Validators
{
    public class CouponUpdateValidator : AbstractValidator<CouponUpdateRequest>
    {
        public CouponUpdateValidator()
        {
            RuleFor(x => x.Id)
                .GreaterThan(0).WithMessage("Id is required and must be greater than 0.");

            RuleFor(x => x.Code)
                .NotEmpty().WithMessage("Code is required.")
                .Matches("^[A-Z]+$").WithMessage("Only letters are allowed.");

            RuleFor(x => x.Description)
                .NotEmpty().WithMessage("Description is required.");

            RuleFor(x => x.DiscountPercentage)
                .NotEmpty().WithMessage("Discount percetage is required.")
                .GreaterThan(0)
                .LessThanOrEqualTo(100);

            RuleFor(x => x.FromDate)
                .NotEmpty().WithMessage("From date is required.");


            RuleFor(x => x.ToDate)
                .NotEmpty().WithMessage("To date is required.")
                .GreaterThan(x => x.FromDate).WithMessage("To date must be greater than from date.");

            RuleFor(x => x.MaxUsage)
                .GreaterThan(0).WithMessage("Max usage is required.");

            RuleFor(x => x.IsActive)
                .NotEmpty().WithMessage("Is active is required.");
        }
    }
}
