namespace Lab5_TodoAPI.DTOs
{
    // ── Auth DTOs ──────────────────────────────────────────
    public class RegisterDto
    {
        public string Username { get; set; } = string.Empty;
        public string Email    { get; set; } = string.Empty;
        public string Password { get; set; } = string.Empty;
    }

    public class LoginDto
    {
        public string Email    { get; set; } = string.Empty;
        public string Password { get; set; } = string.Empty;
    }

    public class AuthResultDto
    {
        public bool   Success { get; set; }
        public string Message { get; set; } = string.Empty;
        public string? Token  { get; set; }
    }

    // ── Todo DTOs ──────────────────────────────────────────
    public class TodoCreateDto
    {
        public string Title       { get; set; } = string.Empty;
        public string Description { get; set; } = string.Empty;
    }

    public class TodoResponseDto
    {
        public string Id          { get; set; } = string.Empty;
        public string Title       { get; set; } = string.Empty;
        public string Description { get; set; } = string.Empty;
        public bool   IsCompleted { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime UpdatedAt { get; set; }
    }
}
