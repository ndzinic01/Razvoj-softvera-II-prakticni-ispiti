using eCommerce.Model.Requests;
using FluentValidation;


namespace eCommerce.Services.Validators
{
    public class ReturnRequestInsertValidator : AbstractValidator<ReturnRequestInsertRequest>
    {
        public ReturnRequestInsertValidator()
        {
            RuleFor(x => x.Reason)
                .NotEmpty().WithMessage("Reason is required.")
                .MinimumLength(10).WithMessage("Resason must contain min 10 characters.");

            RuleFor(x => x.Quantity)
                .NotEmpty().WithMessage("Quantity is required.")
                .GreaterThan(0).WithMessage("Quantity must be greater then 0.");

            RuleFor(x => x.OrderItemId)
                .GreaterThan(0).WithMessage("OrderItemId must be greater than 0.");

            RuleFor(x => x.UserId)
                .GreaterThan(0).WithMessage("UserId must be greater than 0.");

        }
    }
}
