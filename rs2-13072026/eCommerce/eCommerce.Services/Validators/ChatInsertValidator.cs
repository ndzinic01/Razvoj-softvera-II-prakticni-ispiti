using eCommerce.Model.Requests;
using FluentValidation;


namespace eCommerce.Services.Validators
{
    public class ChatInsertValidator : AbstractValidator<ChatInsertRequest>
    {
        public ChatInsertValidator()
        {
            RuleFor(x => x.Name)
                .Must(name => !string.IsNullOrWhiteSpace(name));

            RuleFor(x => x.OtherUserId)
                .GreaterThan(0).WithMessage("UserId is required and must be greater than 0.");
        }
    }
}
