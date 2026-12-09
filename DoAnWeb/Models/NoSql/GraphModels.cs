using System;
using System.Collections.Generic;

namespace DoAnWeb.Models.NoSql
{
    public sealed class GraphProduct
    {
        public int Id { get; set; }
        public int CategoryId { get; set; }
        public string Name { get; set; }
        public bool Available { get; set; }
    }
    public sealed class GraphCategory { public int Id { get; set; } public string Name { get; set; } }
    public sealed class GraphCustomer { public int Id { get; set; } public bool Active { get; set; } }
    public sealed class GraphPurchase
    {
        public int CustomerId { get; set; }
        public int ProductId { get; set; }
        public int Quantity { get; set; }
        public int OrderCount { get; set; }
    }
    public sealed class GraphReview
    {
        public string Id { get; set; }
        public int CustomerId { get; set; }
        public int ProductId { get; set; }
        public int Rating { get; set; }
    }
    public sealed class GraphSnapshot
    {
        public List<GraphProduct> Products { get; set; } = new List<GraphProduct>();
        public List<GraphCategory> Categories { get; set; } = new List<GraphCategory>();
        public List<GraphCustomer> Customers { get; set; } = new List<GraphCustomer>();
        public List<GraphPurchase> Purchases { get; set; } = new List<GraphPurchase>();
        // Null means MongoDB could not be read: preserve the last successful REVIEWED projection.
        public List<GraphReview> Reviews { get; set; }
    }
    public sealed class GraphViewEvent
    {
        public Guid Id { get; set; } = Guid.NewGuid();
        public int CustomerId { get; set; }
        public int ProductId { get; set; }
        public DateTimeOffset ViewedAt { get; set; } = DateTimeOffset.UtcNow;
    }
    public sealed class GraphCandidate { public int ProductId { get; set; } public double Score { get; set; } }
    public sealed class RecommendationPanel
    {
        public List<tb_SanPham> Products { get; set; } = new List<tb_SanPham>();
    }
}
