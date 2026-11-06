using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services.Database;
using FluentValidation;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services
{
    public class PaymentCardService : BaseCRUDService<PaymentCard, PaymentCardResponse, PaymentCardSearch, PaymentCardInsertRequest, PaymentCardUpdateRequest>, IPaymentCardService
    {
        public PaymentCardService(ECommerceDbContext dbContext, IMapper mapper, IValidator<PaymentCardInsertRequest> insertValidator, IValidator<PaymentCardUpdateRequest> updateValidator)
           : base(dbContext, mapper, insertValidator, updateValidator)
        {
        }

        protected override IEnumerable<PaymentCard> ApplyFilters(IEnumerable<PaymentCard> query, PaymentCardSearch? search)
        {
            if (search != null)
            {
              

                if (search.UserId.HasValue)
                {
                    query = query.Where(a => a.UserId == search.UserId.Value);
                }
            }

            return query;
        }

        
    }
}
