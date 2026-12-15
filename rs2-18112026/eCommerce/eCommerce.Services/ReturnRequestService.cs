using eCommerce.Model.Exceptions;
using eCommerce.Model.Requests;
using eCommerce.Model.Responses;
using eCommerce.Model.SearchObjects;
using eCommerce.Services.Database;
using FluentValidation;
using MapsterMapper;
using Microsoft.EntityFrameworkCore;

namespace eCommerce.Services
{
    public class ReturnRequestService : BaseCRUDService<ReturnRequest, ReturnRequestResponse, ReturnRequestSearch, ReturnRequestInsertRequest, ReturnRequestUpdateRequest>, IReturnRequestService
    {
        private readonly IAuthenticatedUserAccessor _userAccessor;
        public ReturnRequestService(ECommerceDbContext dbContext, IMapper mapper, IValidator<ReturnRequestInsertRequest> insertValidator, IValidator<ReturnRequestUpdateRequest> updateValidator,
          IAuthenticatedUserAccessor userAccessor)
           : base(dbContext, mapper, insertValidator, updateValidator)
        {
            _userAccessor = userAccessor;
        }

        protected override IEnumerable<ReturnRequest> ApplyFilters(IEnumerable<ReturnRequest> query, ReturnRequestSearch? search)
        {
            var userId = _userAccessor.GetUserId()
                ?? throw new InvalidOperationException("User id claim is missing.");

            query = query.Where(r => r.UserId == userId);

            if (search?.OrderItemId != null)
                query = query.Where(r => r.OrderItemId == search.OrderItemId);

            return query;
        }

        private async Task<OrderItem> GetValidOrderItem(int orderItemId, int userId)
        {
            var item = await _dbContext.OrderItems
                .Include(i => i.Order)
                .Include(i => i.Product)
                .FirstOrDefaultAsync(i => i.Id == orderItemId);

            if (item == null || item.Order.UserId != userId)
                throw new ClinetException("Stavka narudžbe nije pronađena.");

            if (item.Order.Status == OrderStatus.Cancelled)
                throw new ClinetException("Za otkazanu narudžbu nije moguće podnijeti reklamaciju.");

            return item;
        }

        private async Task CheckQuantity(
            int orderItemId,
            int requestedQuantity,
            int? currentRequestId = null)
        {
            var item = await _dbContext.OrderItems
                .FirstAsync(i => i.Id == orderItemId);

            var previousQuantity = await _dbContext.ReturnRequests
                .Where(r => r.OrderItemId == orderItemId &&
                            r.Status != ReturnStatus.Rejected &&
                            r.Id != currentRequestId)
                .SumAsync(r => (int?)r.Quantity) ?? 0;

            if (previousQuantity + requestedQuantity > item.Quantity)
                throw new ClinetException(
                    "Zbir reklamiranih količina prelazi naručenu količinu.");
        }

        public override async Task<ReturnRequestResponse> InsertAsync(ReturnRequestInsertRequest request)
        {
            var userId = _userAccessor.GetUserId()
                         ?? throw new InvalidOperationException("User id claim is missing.");

            var validationResult = await _insertValidator.ValidateAsync(request);
            if (!validationResult.IsValid)
            {
                throw new ValidationException(validationResult.Errors);
            }

            var item = await GetValidOrderItem(request.OrderItemId, userId);
            await CheckQuantity(item.Id, request.Quantity);

            var entity = new ReturnRequest
            {
                OrderItemId = item.Id,
                OrderItem = item,
                UserId = userId,
                Quantity = request.Quantity,
                Reason = request.Reason.Trim(),
                ReturnDate = DateTime.UtcNow,
                Status = ReturnStatus.Pending
            };

            _dbContext.ReturnRequests.Add(entity);
            await _dbContext.SaveChangesAsync();

            return _mapper.Map<ReturnRequestResponse>(entity);
        }

        public override async Task<ReturnRequestResponse> UpdateAsync( int id,
            ReturnRequestUpdateRequest request)
        {
            var validation = await _updateValidator.ValidateAsync(request);
            if (!validation.IsValid)
                throw new ValidationException(validation.Errors);

            var userId = _userAccessor.GetUserId()
                ?? throw new InvalidOperationException("User id claim is missing.");

            var entity = await _dbContext.ReturnRequests
                .FirstOrDefaultAsync(r => r.Id == id && r.UserId == userId);

            if (entity == null)
                throw new ClinetException("Reklamacija nije pronađena.");

            if (entity.Status != ReturnStatus.Pending)
                throw new ClinetException("Može se izmijeniti samo reklamacija na čekanju.");

            var item = await GetValidOrderItem(request.OrderItemId, userId);
            await CheckQuantity(item.Id, request.Quantity, entity.Id);

            entity.OrderItemId = item.Id;
            entity.OrderItem = item;
            entity.Quantity = request.Quantity;
            entity.Reason = request.Reason.Trim();

            await _dbContext.SaveChangesAsync();

            return _mapper.Map<ReturnRequestResponse>(entity);
        }

        public override async Task DeleteAsync(int id)
        {
            var userId = _userAccessor.GetUserId()
                ?? throw new InvalidOperationException("User id claim is missing.");

            var entity = await _dbContext.ReturnRequests
                .FirstOrDefaultAsync(r => r.Id == id && r.UserId == userId);

            if (entity == null)
                throw new ClinetException("Reklamacija nije pronađena.");

            if (entity.Status != ReturnStatus.Pending)
                throw new ClinetException("Može se obrisati samo reklamacija na čekanju.");

            _dbContext.ReturnRequests.Remove(entity);
            await _dbContext.SaveChangesAsync();
        }

        protected override Task<IQueryable<ReturnRequest>> IncludeRelatedEntitiesAsync(
            ReturnRequestSearch? search,
            IQueryable<ReturnRequest> query = null!)
        {
            query = query
                .Include(r => r.OrderItem)
                    .ThenInclude(i => i.Product)
                .Include(r => r.OrderItem)
                    .ThenInclude(i => i.Order);

            return Task.FromResult(query);
        }
    }

}
