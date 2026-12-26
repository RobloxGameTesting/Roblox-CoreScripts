local function achievementStrengthInNumbers(x: number): boolean
	return x >= 0
end

local AchievementRules = {}

function AchievementRules.AchievementPollster(x: number): boolean
	return x >= 5
end
function AchievementRules.AchievementMarathon(x: number): boolean
	return x >= 3600
end
function AchievementRules.Achievement20DayRoll(x: number): boolean
	return x >= 20
end
function AchievementRules.Achievement10DayRoll(x: number): boolean
	return x >= 10
end
function AchievementRules.Achievement3DayRoll(x: number): boolean
	return x >= 3
end
function AchievementRules.AchievementFoursCompany(x: number): boolean
	return x >= 3
end
function AchievementRules.AchievementOneNameManyFaces(flag: boolean): boolean
	return flag
end
AchievementRules.AchievementStrengthInNumbers = achievementStrengthInNumbers
function AchievementRules.AchievementTrailblazer(x: number): boolean
	return x >= 15
end
function AchievementRules.AchievementExplorer(x: number): boolean
	return x >= 5
end
function AchievementRules.AchievementScout(x: number): boolean
	return x >= 1
end

return AchievementRules