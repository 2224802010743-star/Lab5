using Lab5_TodoAPI.DTOs;
using Lab5_TodoAPI.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace Lab5_TodoAPI.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize] // All endpoints require JWT
    public class TodoController : ControllerBase
    {
        private readonly ITodoService _todoService;

        public TodoController(ITodoService todoService)
        {
            _todoService = todoService;
        }

        private string GetUserId() =>
            User.FindFirstValue(ClaimTypes.NameIdentifier)!;

        // GET api/todo
        [HttpGet]
        public async Task<IActionResult> GetAll()
        {
            var todos = await _todoService.GetAllAsync(GetUserId());
            return Ok(todos);
        }

        // POST api/todo
        [HttpPost]
        public async Task<IActionResult> Create([FromBody] TodoCreateDto dto)
        {
            var todo = await _todoService.CreateAsync(dto, GetUserId());
            return CreatedAtAction(nameof(GetAll), todo);
        }

        // PUT api/todo/{id}
        [HttpPut("{id}")]
        public async Task<IActionResult> Update(string id, [FromBody] TodoCreateDto dto)
        {
            var updated = await _todoService.UpdateAsync(id, dto, GetUserId());
            if (updated == null) return NotFound(new { message = "Todo not found" });
            return Ok(updated);
        }

        // DELETE api/todo/{id}
        [HttpDelete("{id}")]
        public async Task<IActionResult> Delete(string id)
        {
            var deleted = await _todoService.DeleteAsync(id, GetUserId());
            if (!deleted) return NotFound(new { message = "Todo not found" });
            return Ok(new { message = "Deleted successfully" });
        }

        // PATCH api/todo/{id}/complete
        [HttpPatch("{id}/complete")]
        public async Task<IActionResult> ToggleComplete(string id)
        {
            var todo = await _todoService.ToggleCompleteAsync(id, GetUserId());
            if (todo == null) return NotFound(new { message = "Todo not found" });
            return Ok(todo);
        }
    }
}
