namespace SkyWire.Reporting.DataAccess
{
    using SkyWire.Reporting.Models;
    using System.Data.Entity;

    public partial class ReportingContext : DbContext
    {
        public ReportingContext()
            : base("name=ReportingContext")
        {
        }

        public virtual DbSet<Terminal> Terminals { get; set; }
        public virtual DbSet<RevenueCenter> RevenueCenters { get; set; }
        public virtual DbSet<Event> Events { get; set; }
        public virtual DbSet<Order> Orders { get; set; }
        public virtual DbSet<OpenCheck> OpenChecks { get; set; }
        public virtual DbSet<Tip> Tips { get; set; }
        public virtual DbSet<TimePunch> TimePunches { get; set; }
        public virtual DbSet<User> Users { get; set; }
        public virtual DbSet<NoSale> NoSales { get; set; }

        protected override void OnModelCreating(DbModelBuilder modelBuilder)
        {
            modelBuilder
                .Entity<Discount>()
                .Property(e => e.Rate)
                .HasPrecision(18, 10);

            modelBuilder
                .Entity<Gratuity>()
                .Property(e => e.Rate)
                .HasPrecision(18, 10);

            modelBuilder
                .Entity<Payment>()
                .HasOptional(e => e.PaymentAccount)
                .WithRequired(e => e.Payment);

            modelBuilder
                .Entity<Payment>()
                .HasMany(e => e.PaymentResponses)
                .WithRequired(e => e.Payment)
                .WillCascadeOnDelete(false);

            modelBuilder
                .Entity<Order>()
                .HasMany(e => e.OrderCustomers)
                .WithRequired(e => e.Order)
                .WillCascadeOnDelete(false);

            modelBuilder
                .Entity<Order>()
                .HasMany(e => e.GiftCardsSold)
                .WithRequired(e => e.Order)
                .WillCascadeOnDelete(false);

            modelBuilder
                .Entity<ServiceCharge>()
                .Property(e => e.Rate)
                .HasPrecision(18, 10);

            modelBuilder
                .Entity<Tax>()
                .Property(e => e.Rate)
                .HasPrecision(18, 10);

            modelBuilder
                .Entity<UserRole>()
                .HasMany(e => e.UserRolePermissions)
                .WithRequired(e => e.UserRole)
                .WillCascadeOnDelete(false);

            modelBuilder
                .Entity<User>()
                .HasMany(e => e.UserRoles)
                .WithRequired(e => e.User)
                .WillCascadeOnDelete(false);

            modelBuilder
                .Entity<OpenCheck>()
                .HasMany(e => e.OpenCheckPayments)
                .WithRequired(e => e.OpenCheck)
                .WillCascadeOnDelete(false);
        }
    }
}
