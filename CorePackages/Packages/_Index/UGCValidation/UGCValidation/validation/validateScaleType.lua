local Package = script.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)

local Analytics = require(Package.Analytics)

local function validateScaleType(p, p2)
	if not p then
		return true
	end

	if not Constants.AvatarPartScaleTypes[p.Value] then
		Analytics.reportFailure(
			Analytics.ErrorType.validateScaleType_InvalidAvatarPartScaleType,
			nil,
			p2
		)
		assert(p.Parent)

		return false, { string.format(
				"The AvatarPartScaleType value in '%s' is invalid. Please, verify the value you are using is either Classic, ProportionsSlender, or ProportionsNormal.",
				p.Parent.Name
			) }
	end
	return true
end

return validateScaleType