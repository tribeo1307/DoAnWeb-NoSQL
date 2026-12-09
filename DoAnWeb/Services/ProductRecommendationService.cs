using System;
using System.Data.Entity;
using System.Linq;
using System.Threading.Tasks;
using DoAnWeb.Models.NoSql;
using DoAnWeb.Repositories;

namespace DoAnWeb.Services
{
    public sealed class ProductRecommendationService
    {
        private readonly WebBanHangDienTuEntities db;
        private readonly IProductGraphRepository graph;
        public ProductRecommendationService(WebBanHangDienTuEntities db, IProductGraphRepository graph) { this.db = db; this.graph = graph; }
        public async Task<RecommendationPanel> ForProductAsync(int productId, int? customerId, int count = 4)
        {
            if (productId <= 0 || count < 1 || count > 8) throw new ArgumentException("Sản phẩm hoặc số lượng gợi ý không hợp lệ.");
            var current = await db.tb_SanPham.AsNoTracking().FirstOrDefaultAsync(p => p.Id == productId && p.HienThi != false).ConfigureAwait(false);
            if (current == null) throw new System.Collections.Generic.KeyNotFoundException();
            if (customerId.HasValue && !await db.tb_TaiKhoan.AnyAsync(c => c.Id == customerId.Value && c.HoatDong == true).ConfigureAwait(false)) customerId = null;
            var purchased = customerId.HasValue ? await db.tb_ChiTietDonHang.Where(line => line.tb_DonHang.TaiKhoanId == customerId && line.tb_DonHang.TrangThai >= 2 && line.tb_DonHang.TrangThai <= 5).Select(line => line.SanPhamId).Distinct().ToListAsync().ConfigureAwait(false) : new System.Collections.Generic.List<int>();
            var panel = new RecommendationPanel();
            var available = db.tb_SanPham.AsNoTracking().Where(p => p.Id != productId && p.HienThi != false && p.SoLuong > 0 && p.tb_DanhMuc.HienThi != false && !purchased.Contains(p.Id));
            if (graph != null)
            {
                try
                {
                    var ranked = await graph.RecommendAsync(productId, customerId, Math.Min(count * 8, 64)).ConfigureAwait(false);
                    var ids = ranked.Select(item => item.ProductId).Distinct().ToList();
                    var products = await available.Where(p => ids.Contains(p.Id)).ToListAsync().ConfigureAwait(false);
                    var byId = products.ToDictionary(p => p.Id);
                    panel.Products = ids.Where(byId.ContainsKey).Select(id => byId[id]).Take(count).ToList();
                }
                catch (Exception ex) { System.Diagnostics.Trace.TraceWarning("Product graph recommendation deferred: {0}", ex.GetType().FullName); }
            }
            var selected = panel.Products.Select(p => p.Id).ToList();
            if (panel.Products.Count < count)
                panel.Products.AddRange(await available.Where(p => !selected.Contains(p.Id)).OrderByDescending(p => p.DanhMucId == current.DanhMucId).ThenByDescending(p => p.LuotXem).ThenBy(p => p.Id).Take(count - panel.Products.Count).ToListAsync().ConfigureAwait(false));
            return panel;
        }
    }
}
