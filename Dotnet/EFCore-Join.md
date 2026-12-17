# EF Core: Joining Entities

The LINQ join operator allows us to join multiple entities (tables) on one or more properties (columns). By default, it performs an **inner join**.

It is always advisable to use navigation properties (`Include`, or projecting `x.Navigation.Property`) to query related data. Use the join operators only if the entities do not have navigation properties defined, or you want to fine-tune the generated queries for performance.

The examples use the [Chinook](https://github.com/lerocha/chinook-database) sample database. EF Core tooling and migrations are documented in [EFCore.md](EFCore.md).

## Query Syntax

The following query joins the `Track` and `MediaType` tables on the `MediaTypeId` column. The `join ... on ... equals ...` clause compares the keys; the query looks very similar to an SQL join.

```cs
using var db = new ChinookContext();

var tracks = (
    from t in db.Track
    join m in db.MediaType on t.MediaTypeId equals m.MediaTypeId
    select new
    {
        t.Name,
        t.Composer,
        MediaType = m.Name
    })
    .Take(5);

foreach (var t in tracks)
{
    Console.WriteLine("{0} {1} {2}", t.Name, t.Composer, t.MediaType);
}
```

## Method Syntax

The method syntax uses the `Join` extension method:

```cs
public static IQueryable<TResult> Join<TOuter, TInner, TKey, TResult>(
    this IQueryable<TOuter> outer,                      // The first sequence (e.g. Track)
    IEnumerable<TInner> inner,                          // The sequence to join (e.g. MediaType)
    Expression<Func<TOuter, TKey>> outerKeySelector,    // Key from the first sequence: t => t.MediaTypeId
    Expression<Func<TInner, TKey>> innerKeySelector,    // Key from the second sequence: m => m.MediaTypeId
    Expression<Func<TOuter, TInner, TResult>> resultSelector) // Creates the result from two matching elements
```

```cs
using var db = new ChinookContext();

var tracks = db.Track
    .Join(db.MediaType,
        t => t.MediaTypeId,
        m => m.MediaTypeId,
        (t, m) => new
        {
            t.Name,
            t.Composer,
            MediaType = m.Name
        })
    .Take(5);
```

Another example joining `Customer` and `Employee` (support representative):

```cs
var customers = db.Customer
    .Join(db.Employee,
        c => c.SupportRepId,
        e => (int?)e.EmployeeId,
        (c, e) => new
        {
            CustomerName = c.FirstName,
            CustomerState = c.State,
            EmployeeName = e.FirstName,
            EmployeeState = e.State,
        })
    .Take(5);
```

## Join on Multiple Columns

To join on more than one column (composite keys), compare anonymous types. The property **names and types** of both anonymous types must match.

```cs
// Query syntax
var result = (
    from c in db.Customer
    join e in db.Employee
        on new { Id = c.SupportRepId, c.State } equals new { Id = (int?)e.EmployeeId, e.State }
    select new
    {
        CustomerName = c.FirstName,
        CustomerState = c.State,
        EmployeeName = e.FirstName,
        EmployeeState = e.State,
    })
    .Take(5);

// Method syntax
var result2 = db.Customer
    .Join(db.Employee,
        c => new { Id = c.SupportRepId, c.State },
        e => new { Id = (int?)e.EmployeeId, e.State },
        (c, e) => new
        {
            CustomerName = c.FirstName,
            CustomerState = c.State,
            EmployeeName = e.FirstName,
            EmployeeState = e.State,
        })
    .Take(5);
```

## Joining Three or More Tables

The following queries return all invoices of the track "Bohemian Rhapsody" with quantity and price. They join `Track`, `InvoiceLine` and `Invoice`; repeat the join for more tables.

```cs
// Query syntax
var invoices = (
    from t in db.Track
    join il in db.InvoiceLine on t.TrackId equals il.TrackId
    join i in db.Invoice on il.InvoiceId equals i.InvoiceId
    where t.Name == "Bohemian Rhapsody"
    select new
    {
        TrackName = t.Name,
        t.TrackId,
        i.InvoiceId,
        i.InvoiceDate,
        il.Quantity,
        il.UnitPrice
    })
    .ToList();

// Method syntax: project whole rows from the first join, then join again
var invoices2 = db.Track
    .Join(db.InvoiceLine,
        t => t.TrackId,
        il => il.TrackId,
        (t, il) => new { Track = t, InvoiceLine = il })
    .Join(db.Invoice,
        x => x.InvoiceLine.InvoiceId,
        i => i.InvoiceId,
        (x, i) => new
        {
            TrackName = x.Track.Name,
            x.Track.TrackId,
            i.InvoiceId,
            i.InvoiceDate,
            x.InvoiceLine.Quantity,
            x.InvoiceLine.UnitPrice
        })
    .Where(r => r.TrackName == "Bohemian Rhapsody")
    .ToList();
```

## Left Join

All joins above are translated to `INNER JOIN`. A left join returns all rows of the left table even if there is no match in the right table.

### EF Core 10 and later: LeftJoin

.NET 10 added the `LeftJoin` (and `RightJoin`) LINQ operators, which EF Core 10 translates to `LEFT JOIN`:

```cs
var result = db.Customer
    .LeftJoin(db.Employee,
        c => c.SupportRepId,
        e => (int?)e.EmployeeId,
        (c, e) => new
        {
            CustomerName = c.FirstName,
            EmployeeName = e == null ? null : e.FirstName
        })
    .ToList();
```

### Earlier versions: GroupJoin + DefaultIfEmpty

In query syntax use `join ... into` followed by `DefaultIfEmpty()`:

```cs
// Query syntax
var result = (
    from c in db.Customer
    join e in db.Employee on c.SupportRepId equals (int?)e.EmployeeId into employees
    from e in employees.DefaultIfEmpty()
    select new
    {
        CustomerName = c.FirstName,
        EmployeeName = e == null ? null : e.FirstName
    })
    .ToList();

// Method syntax
var result2 = db.Customer
    .GroupJoin(db.Employee,
        c => c.SupportRepId,
        e => (int?)e.EmployeeId,
        (c, employees) => new { c, employees })
    .SelectMany(
        x => x.employees.DefaultIfEmpty(),
        (x, e) => new
        {
            CustomerName = x.c.FirstName,
            EmployeeName = e == null ? null : e.FirstName
        })
    .ToList();
```

## Inspecting the Generated SQL

```cs
string sql = query.ToQueryString();
```

## References

* https://www.tektutorialshub.com/entity-framework-core/join-query-in-ef-core/
* https://learn.microsoft.com/en-us/ef/core/querying/complex-query-operators
* https://learn.microsoft.com/en-us/ef/core/what-is-new/ef-core-10.0/whatsnew
