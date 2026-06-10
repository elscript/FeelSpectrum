using FeelSpectrum.Core.Entities;
using FeelSpectrum.Core.Interfaces;
using FeelSpectrum.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace FeelSpectrum.Infrastructure.Repositories;

public class SessionRepository : ISessionRepository
{
    private readonly AppDbContext _db;
    public SessionRepository(AppDbContext db) => _db = db;

    public async Task<Session?> GetByIdAsync(Guid id) =>
        await _db.Sessions
            .Include(s => s.Messages)
            .Include(s => s.Spectrum)
            .FirstOrDefaultAsync(s => s.Id == id);

    public async Task<List<Session>> GetByUserIdAsync(string userId) =>
        await _db.Sessions
            .Include(s => s.Spectrum)
            .Where(s => s.UserId == userId && s.Status == SessionStatus.Finished)
            .OrderByDescending(s => s.CreatedAt)
            .ToListAsync();

    public async Task<Session> CreateAsync(Session session)
    {
        _db.Sessions.Add(session);
        await _db.SaveChangesAsync();
        return session;
    }

    public async Task UpdateAsync(Session session)
    {
        _db.Sessions.Update(session);
        await _db.SaveChangesAsync();
    }

    public async Task<List<Message>> GetMessagesAsync(Guid sessionId) =>
        await _db.Messages
            .Where(m => m.SessionId == sessionId)
            .OrderBy(m => m.CreatedAt)
            .ToListAsync();

    public async Task AddMessageAsync(Message message)
    {
        _db.Messages.Add(message);
        await _db.SaveChangesAsync();
    }

    public async Task AddEmotionsAsync(List<EmotionEntry> emotions)
    {
        _db.EmotionEntries.AddRange(emotions);
        await _db.SaveChangesAsync();
    }
}
