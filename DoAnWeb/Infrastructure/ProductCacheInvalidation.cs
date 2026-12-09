using System.Data.Entity;
using System.Linq;

namespace DoAnWeb
{
    public partial class WebBanHangDienTuEntities
    {
        public override int SaveChanges()
        {
            ChangeTracker.DetectChanges();
            var catalogChanged = ChangeTracker.Entries().Any(entry =>
                (entry.State == EntityState.Added || entry.State == EntityState.Modified || entry.State == EntityState.Deleted) &&
                ((entry.Entity is tb_SanPham && (entry.State != EntityState.Modified || entry.CurrentValues.PropertyNames.Any(name => name != "LuotXem" && entry.Property(name).IsModified))) ||
                 entry.Entity is tb_DanhMuc || entry.Entity is tb_ThuongHieu || entry.Entity is tb_ThongSo || entry.Entity is tb_AnhSanPham));
            var result = base.SaveChanges();
            if (catalogChanged) Services.ProductCacheService.Invalidate();
            return result;
        }
    }
}
