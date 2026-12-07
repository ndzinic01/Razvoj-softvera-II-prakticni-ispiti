using eCommerce.Services;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using Microsoft.AspNetCore.Mvc;
using eCommerce.Model.Requests;

namespace eCommerce.WebAPI.Controllers;

public class ProductDiscountsController : BaseCRUDController<ProductDiscountResponse, ProductDiscountSearch, ProductDiscountInsertRequest, ProductDiscountUpdateRequest, IProductDiscountService>
{
    public ProductDiscountsController(IProductDiscountService ProductDiscountService) : base(ProductDiscountService)
    {
    }
}
