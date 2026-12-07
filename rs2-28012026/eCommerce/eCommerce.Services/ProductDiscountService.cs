using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services.Database;
using FluentValidation;
using MapsterMapper;


namespace eCommerce.Services
{
    public class ProductDiscountService : BaseCRUDService<ProductDiscount, ProductDiscountResponse, ProductDiscountSearch, ProductDiscountInsertRequest, ProductDiscountUpdateRequest>, IProductDiscountService
    {
        public ProductDiscountService(ECommerceDbContext dbContext, IMapper mapper, IValidator<ProductDiscountInsertRequest> insertValidator, IValidator<ProductDiscountUpdateRequest> updateValidator)
           : base(dbContext, mapper, insertValidator, updateValidator)
        {
        }

        protected override IEnumerable<ProductDiscount> ApplyFilters(IEnumerable<ProductDiscount> query, ProductDiscountSearch? search)
        {
            if (search != null)
            {
                if (search.ProductId.HasValue)
                {
                    query = query.Where(a => a.ProductId == search.ProductId.Value);
                }
            }

            return query;
        }
    }
}
