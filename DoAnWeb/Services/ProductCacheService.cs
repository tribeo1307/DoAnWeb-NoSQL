using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using DoAnWeb.Infrastructure;
using DoAnWeb.Repositories;

namespace DoAnWeb.Services
{
    public sealed class CachedProductDetails
    {
        public tb_SanPham Product { get; set; }
        public List<tb_SanPham> Related { get; set; }
        public List<tb_AnhSanPham> Images { get; set; }
    }

    public sealed class ProductCacheService
    {
        public CachedProductDetails Get(WebBanHangDienTuEntities sql, int id)
        {
            RedisProductCacheRepository cache = null;
            string generation = null;
            try
            {
                cache = new RedisProductCacheRepository();
                generation = cache.Generation();
                var cached = cache.Get<CachedProductDetails>(id, generation);
                if (cached != null) return cached;
            }
            catch (Exception ex) { RedisConnection.LogUnavailable(ex); cache = null; }

            var product = sql.tb_SanPham.AsNoTracking().Include(p => p.tb_DanhMuc)
                .Include(p => p.tb_ThuongHieu).Include(p => p.tb_ThongSo).FirstOrDefault(p => p.Id == id);
            if (product == null || product.HienThi == false) return null;
            var copy = Scalars(product);
            copy.tb_DanhMuc = product.tb_DanhMuc == null ? null : Scalars(product.tb_DanhMuc);
            copy.tb_ThuongHieu = product.tb_ThuongHieu == null ? null : Scalars(product.tb_ThuongHieu);
            copy.tb_ThongSo = product.tb_ThongSo.Select(Scalars).ToList();
            var details = new CachedProductDetails
            {
                Product = copy,
                Related = sql.tb_SanPham.AsNoTracking().Where(p => p.DanhMucId == product.DanhMucId && p.Id != id && p.HienThi == true && p.SoLuong > 0)
                    .OrderByDescending(p => p.LuotXem).Take(4).ToList().Select(Scalars).ToList(),
                Images = sql.tb_AnhSanPham.AsNoTracking().Where(a => a.SanPhamId == id).OrderByDescending(a => a.LaAnhMacDinh)
                    .ToList().Select(Scalars).ToList()
            };
            if (cache != null)
            {
                try { cache.Set(id, generation, details); }
                catch (Exception ex) { RedisConnection.LogUnavailable(ex); }
            }
            return details;
        }

        // Serialize plain snapshots, never EF proxies or circular navigation graphs.
        private static T Scalars<T>(T entity) where T : class, new()
        {
            var copy = new T();
            foreach (var property in typeof(T).GetProperties().Where(p => p.CanRead && p.CanWrite && (p.PropertyType.IsValueType || p.PropertyType == typeof(string))))
                property.SetValue(copy, property.GetValue(entity));
            return copy;
        }

        public static void Invalidate()
        {
            try { new RedisProductCacheRepository().Invalidate(); }
            catch (Exception ex) { RedisConnection.LogUnavailable(ex); }
        }
    }
}
