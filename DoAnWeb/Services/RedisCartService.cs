using DoAnWeb.Infrastructure;
using DoAnWeb.Models;
using DoAnWeb.Repositories;
using System.Web;

namespace DoAnWeb.Services
{
    public sealed class RedisCartService
    {
        private readonly RedisCartRepository repository;
        public RedisCartService() : this(new RedisCartRepository()) { }
        public RedisCartService(RedisCartRepository repository) { this.repository = repository; }

        public static string Owner(HttpContextBase context)
        {
            var customer = context.Session["User"] as UserSessionViewModel;
            return customer != null ? "customer:" + customer.Id : "session:" + RedisConnection.Hash(context.Session.SessionID);
        }

        public ShoppingCart Get(HttpContextBase context)
        {
            var owner = Owner(context);
            var requestKey = "RedisCart:" + owner;
            var snapshot = context.Items[requestKey] as RedisCartSnapshot;
            if (snapshot != null) return snapshot.Cart;
            if (context.Session["User"] != null && !Equals(context.Session["RedisGuestCartChecked"], true))
            {
                var guestOwner = "session:" + RedisConnection.Hash(context.Session.SessionID);
                var guest = repository.Load(guestOwner);
                if (!guest.Cart.IsEmpty())
                {
                    repository.ImportSession(owner, "guest:" + context.Session.SessionID, guest.Cart);
                    repository.Save(guestOwner, new ShoppingCart(), guest.Value);
                }
                context.Session["RedisGuestCartChecked"] = true;
            }
            var legacy = context.Session["Cart"] as ShoppingCart;
            if (legacy != null)
            {
                repository.ImportSession(owner, context.Session.SessionID, legacy);
                // Remove the old cart only after Redis confirms the import.
                context.Session.Remove("Cart");
            }
            snapshot = repository.Load(owner);
            context.Items[requestKey] = snapshot;
            return snapshot.Cart;
        }

        public void Save(HttpContextBase context, ShoppingCart cart)
        {
            Get(context);
            var owner = Owner(context);
            var snapshot = (RedisCartSnapshot)context.Items["RedisCart:" + owner];
            snapshot.Value = repository.Save(owner, cart, snapshot.Value);
            snapshot.Cart = cart;
        }

        public void Clear(HttpContextBase context) { Save(context, new ShoppingCart()); }

        public void CompleteCheckout(HttpContextBase context, int orderId, ShoppingCart ordered)
        {
            var owner = Owner(context);
            context.Items["RedisCart:" + owner] = repository.CompleteCheckout(owner, orderId, ordered);
        }
    }
}
