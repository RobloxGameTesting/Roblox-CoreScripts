local AuthSignup = script:FindFirstAncestor("AuthSignup")
local parent = AuthSignup.Parent

local AuthCommon = require(parent.AuthCommon)
local Birthday = AuthCommon.Models.Birthday
local DateHelper = require(parent.Time).DateHelper

local function validateBirthday(month, day, year, p)
	local validDate = DateHelper:isValidDate(month, day, year)
	local birthday = Birthday.new({
		Month = month,
		Day = day,
		Year = year,
	})
	local ageInYears = birthday:GetAgeInYears()
	if ageInYears < p then
		validDate = false
	end
	return validDate
end

return validateBirthday