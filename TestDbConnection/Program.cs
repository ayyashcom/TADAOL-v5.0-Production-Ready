using System;
using Npgsql;

Console.WriteLine("Testing Npgsql Connection...");

var connectionString = "Host=localhost;Port=5432;Database=tadaol_db;Username=postgres;Password=12345;";
Console.WriteLine($"Connection string: {connectionString}");

try
{
    using var conn = new NpgsqlConnection(connectionString);
    Console.WriteLine("Opening connection...");
    conn.Open();
    Console.WriteLine("✅ Connection successful!");
    
    using var cmd = new NpgsqlCommand("SELECT version()", conn);
    var version = cmd.ExecuteScalar();
    Console.WriteLine($"PostgreSQL version: {version}");
    
    conn.Close();
    Console.WriteLine("✅ Connection closed successfully!");
}
catch (Exception ex)
{
    Console.WriteLine($"❌ Error: {ex.GetType().Name}: {ex.Message}");
    Console.WriteLine($"Full error: {ex}");
}
