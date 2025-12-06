using Microsoft.AspNetCore.Mvc;
using Tadaol.Application.Services;
using Tadaol.Domain.Entities;

namespace Tadaol.API.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class TradingLevelsController : ControllerBase
    {
        private readonly ITradingLevelService _tradingLevelService;

        public TradingLevelsController(ITradingLevelService tradingLevelService)
        {
            _tradingLevelService = tradingLevelService;
        }

        [HttpGet]
        public async Task<IActionResult> GetAll()
        {
            var tradingLevels = await _tradingLevelService.GetAllAsync();
            return Ok(tradingLevels);
        }

        [HttpGet("{id}")]
        public async Task<IActionResult> GetById(Guid id)
        {
            var tradingLevel = await _tradingLevelService.GetByIdAsync(id);
            if (tradingLevel == null) return NotFound();
            return Ok(tradingLevel);
        }

        [HttpGet("level/{levelNumber}")]
        public async Task<IActionResult> GetByLevelNumber(int levelNumber)
        {
            var tradingLevel = await _tradingLevelService.GetByLevelNumberAsync(levelNumber);
            if (tradingLevel == null) return NotFound();
            return Ok(tradingLevel);
        }

        [HttpPost]
        public async Task<IActionResult> Create([FromBody] TradingLevel tradingLevel)
        {
            var created = await _tradingLevelService.CreateAsync(tradingLevel);
            return CreatedAtAction(nameof(GetById), new { id = created.Id }, created);
        }

        [HttpPut("{id}")]
        public async Task<IActionResult> Update(Guid id, [FromBody] TradingLevel tradingLevel)
        {
            var updated = await _tradingLevelService.UpdateAsync(id, tradingLevel);
            if (updated == null) return NotFound();
            return Ok(updated);
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> Delete(Guid id)
        {
            var result = await _tradingLevelService.DeleteAsync(id);
            if (!result) return NotFound();
            return NoContent();
        }
    }
}
