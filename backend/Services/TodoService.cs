using Lab5_TodoAPI.DTOs;
using Lab5_TodoAPI.Models;
using MongoDB.Driver;

namespace Lab5_TodoAPI.Services
{
    public interface ITodoService
    {
        Task<List<TodoResponseDto>> GetAllAsync(string userId);
        Task<TodoResponseDto>       CreateAsync(TodoCreateDto dto, string userId);
        Task<TodoResponseDto?>      UpdateAsync(string id, TodoCreateDto dto, string userId);
        Task<bool>                  DeleteAsync(string id, string userId);
        Task<TodoResponseDto?>      ToggleCompleteAsync(string id, string userId);
    }

    public class TodoService : ITodoService
    {
        private readonly IMongoCollection<Todo> _todos;

        public TodoService(IMongoDatabase db)
        {
            _todos = db.GetCollection<Todo>("todos");
        }

        public async Task<List<TodoResponseDto>> GetAllAsync(string userId)
        {
            var todos = await _todos.Find(t => t.UserId == userId).ToListAsync();
            return todos.Select(ToDto).ToList();
        }

        public async Task<TodoResponseDto> CreateAsync(TodoCreateDto dto, string userId)
        {
            var todo = new Todo
            {
                Title       = dto.Title,
                Description = dto.Description,
                UserId      = userId
            };
            await _todos.InsertOneAsync(todo);
            return ToDto(todo);
        }

        public async Task<TodoResponseDto?> UpdateAsync(string id, TodoCreateDto dto, string userId)
        {
            var filter = Builders<Todo>.Filter.Where(t => t.Id == id && t.UserId == userId);
            var update = Builders<Todo>.Update
                .Set(t => t.Title,       dto.Title)
                .Set(t => t.Description, dto.Description)
                .Set(t => t.UpdatedAt,   DateTime.UtcNow);

            var todo = await _todos.FindOneAndUpdateAsync(filter, update,
                new FindOneAndUpdateOptions<Todo> { ReturnDocument = ReturnDocument.After });

            return todo == null ? null : ToDto(todo);
        }

        public async Task<bool> DeleteAsync(string id, string userId)
        {
            var result = await _todos.DeleteOneAsync(t => t.Id == id && t.UserId == userId);
            return result.DeletedCount > 0;
        }

        public async Task<TodoResponseDto?> ToggleCompleteAsync(string id, string userId)
        {
            var todo = await _todos.Find(t => t.Id == id && t.UserId == userId).FirstOrDefaultAsync();
            if (todo == null) return null;

            var update = Builders<Todo>.Update
                .Set(t => t.IsCompleted, !todo.IsCompleted)
                .Set(t => t.UpdatedAt,   DateTime.UtcNow);

            var updated = await _todos.FindOneAndUpdateAsync<Todo>(
                t => t.Id == id,
                update,
                new FindOneAndUpdateOptions<Todo> { ReturnDocument = ReturnDocument.After });

            return updated == null ? null : ToDto(updated);
        }

        private static TodoResponseDto ToDto(Todo t) => new()
        {
            Id          = t.Id,
            Title       = t.Title,
            Description = t.Description,
            IsCompleted = t.IsCompleted,
            CreatedAt   = t.CreatedAt,
            UpdatedAt   = t.UpdatedAt
        };
    }
}
