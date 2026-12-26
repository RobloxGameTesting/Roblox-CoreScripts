local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Badge = Foundation.Badge
local useLocalization = require(parent.Localization).Hooks.useLocalization

local useRemainingTime = require(AvatarExperienceUIKit.Utils.useRemainingTime)

local function getTimerText(remainingTime, localization) -- 1 equivalent call inferred from this helper
	local unit = remainingTime.unit
	local flag = remainingTime.value ~= 1

	if unit == "days" then
		return if flag then localization.dayPlural else localization.daySingular
	elseif unit == "hours" then
		return if flag then localization.hourPlural else localization.hourSingular
	elseif unit == "minutes" then
		return if flag then localization.minutePlural else localization.minuteSingular
	end
	return if flag then localization.secondPlural else localization.secondSingular
end

local function TimerBadge(props)
	local remainingTime = useRemainingTime(props.endTime)

	local number = if remainingTime then remainingTime.value else 0

	local localization = useLocalization({
		daySingular = "Feature.Catalog.Label.Timer.Day.Singular",
		dayPlural = { "Feature.Catalog.Label.Timer.Day.Plural", number = number },
		hourSingular = "Feature.Catalog.Label.Timer.Hour.Singular",
		hourPlural = { "Feature.Catalog.Label.Timer.Hour.Plural", number = number },
		minuteSingular = "Feature.Catalog.Label.Timer.Minute.Singular",
		minutePlural = { "Feature.Catalog.Label.Timer.Minute.Plural", number = number },
		secondSingular = "Feature.Catalog.Label.Timer.Second.Singular",
		secondPlural = { "Feature.Catalog.Label.Timer.Second.Plural", number = number },
	})

	if not remainingTime or remainingTime.value < 0 then
		return nil
	end

	return React.createElement(Badge, {
		LayoutOrder = props.LayoutOrder,
		text = getTimerText(remainingTime, localization), -- inferred equivalent call
		variant = props.badgeVariant,
	})
end

return TimerBadge