using eCommerce.Services;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using Microsoft.AspNetCore.Mvc;
using eCommerce.Model.Requests;

namespace eCommerce.WebAPI.Controllers;

public class ReturnRequestsController : BaseCRUDController<ReturnRequestResponse, ReturnRequestSearch, ReturnRequestInsertRequest, ReturnRequestUpdateRequest, IReturnRequestService>
{
    public ReturnRequestsController(IReturnRequestService returnRequestService) : base(returnRequestService)
    {
    }
}
