/// Максимальное число детских профилей на одного родителя (как в API).
const kMaxChildProfiles = 4;

/// Можно ли создать ещё один профиль.
bool canCreateMoreChildProfiles(int currentCount) =>
    currentCount < kMaxChildProfiles;
