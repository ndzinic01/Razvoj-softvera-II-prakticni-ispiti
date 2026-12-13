using eCommerce.Services;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using Microsoft.AspNetCore.Mvc;
using eCommerce.Model.Requests;

namespace eCommerce.WebAPI.Controllers;

public class CouponUsagesController : BaseCRUDController<CouponUsageResponse, CouponUsageSearch, CouponUsageInsertRequest, CouponUsageUpdateRequest, ICouponUsageService>
{
    public CouponUsagesController(ICouponUsageService couponUsageService) : base(couponUsageService)
    {
    }
}
