using eCommerce.Model.Exceptions;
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
    public class CouponUsageService : BaseCRUDService<CouponUsage, CouponUsageResponse, CouponUsageSearch, CouponUsageInsertRequest, CouponUsageUpdateRequest>, ICouponUsageService
    {
        public CouponUsageService(ECommerceDbContext dbContext, IMapper mapper, IValidator<CouponUsageInsertRequest> insertValidator, IValidator<CouponUsageUpdateRequest> updateValidator)
           : base(dbContext, mapper, insertValidator, updateValidator)
        {
        }

        protected override IEnumerable<CouponUsage> ApplyFilters(IEnumerable<CouponUsage> query, CouponUsageSearch? search)
        {
            return query;
        }

        public override async Task<CouponUsageResponse> InsertAsync(CouponUsageInsertRequest request)
        {
            var result = await _insertValidator.ValidateAsync(request);

            if (!result.IsValid)
            {
                throw new ValidationException(result.Errors);
            }

            var coupon = await _dbContext.Coupons
                .FirstOrDefaultAsync(c => c.Id == request.CouponId);

            if (coupon == null)
            {
                throw new ClinetException("Kupon nije pronađen.");
            }

            var usageCount = await _dbContext.CouponUsages
                .CountAsync(u => u.CouponId == coupon.Id);

            if (usageCount >= coupon.MaxUsage)
            {
                throw new ClinetException("Kupon je dostigao maksimalan broj korištenja.");
            }

            var order = await _dbContext.Orders
                .FirstOrDefaultAsync(o => o.Id == request.OrderId &&
                o.UserId == request.UserId);

            if(order == null)
            {
                throw new ClinetException("Narudžba nije pronađena.");
            }

            var discountAmount = order.TotalAmount * coupon.DiscountPercentage / 100m;

            var usage = new CouponUsage
            {
                CouponId = coupon.Id,
                UserId = request.UserId,
                UsageDate = DateTime.UtcNow,
                DiscountAmount = discountAmount
            };

            _dbContext.CouponUsages.Add(usage);
            await _dbContext.SaveChangesAsync();

            return _mapper.Map<CouponUsageResponse>(usage);
        }
    }
}
