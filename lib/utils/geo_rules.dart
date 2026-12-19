bool isWithinRadius(double distance, double radius) => distance <= radius;

bool isSessionActive(DateTime now, DateTime expiry) => now.isBefore(expiry);