using eCommerce.Model.Requests;
using FluentValidation;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services.Validators
{
    public class CouponUsageUpdateValidator : AbstractValidator<CouponUsageUpdateRequest>
    {
        public CouponUsageUpdateValidator()
        {
            RuleFor(x => x.Id)
                .GreaterThan(0).WithMessage("Id is required and must be greater than 0.");

            RuleFor(x => x.CouponId)
                .GreaterThan(0).WithMessage("ProductId is required and must be greater than 0.");

            RuleFor(x => x.UserId)
                .GreaterThan(0).WithMessage("ProductId is required and must be greater than 0.");
        }
    }
}
