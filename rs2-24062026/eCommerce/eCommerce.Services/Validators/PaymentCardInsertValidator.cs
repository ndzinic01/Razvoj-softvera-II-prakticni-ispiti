using eCommerce.Model.Requests;
using FluentValidation;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services.Validators
{
    public class PaymentCardInsertValidator : AbstractValidator<PaymentCardInsertRequest>
    {
        public PaymentCardInsertValidator()
        {
            RuleFor(x => x.CardNumber)
                .NotEmpty().WithMessage("Card number is required.")
                .Length(12).WithMessage("Card number must have exactly 12 digits.")
                .Matches("^[0-9]+$").WithMessage("Only digits are allowed.");

            RuleFor(x => x.CVC)
               .NotEmpty().WithMessage("CVC is required.")
               .Length(3).WithMessage("CVC must have exactly 3 digits.")
               .Matches("^[0-9]+$").WithMessage("Only digits are allowed.");

            RuleFor(x => x.ExpirationDate)
                .GreaterThan(DateTime.Now).WithMessage("Expiration date must be in future.");

            RuleFor(x => x.Balance)
                .GreaterThanOrEqualTo(0).WithMessage("Balance must be greater or equal to 0.");

            RuleFor(x => x.UserId)
                .GreaterThan(0).WithMessage("UserId is required and must be greater than 0.");
        }
    }
}
