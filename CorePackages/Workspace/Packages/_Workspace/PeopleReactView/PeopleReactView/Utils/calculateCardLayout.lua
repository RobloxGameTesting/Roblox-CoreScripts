local PeopleReactView = script:FindFirstAncestor("PeopleReactView")

local Constants = require(PeopleReactView.Constants)

return function(p: number, p2: number, p3: number): (number, number)
	local value = math.floor(p2 / p)
	local clamped = math.clamp(
		value,
		Constants.PEOPLEPAGE.PEOPLE_CARDS.MIN_CARD_COLUMNS,
		Constants.PEOPLEPAGE.PEOPLE_CARDS.MAX_CARD_COLUMNS
	)

	local rounded = math.ceil(p3 * (clamped - 1) / clamped)
	local difference = math.floor(p2 / clamped) - rounded

	return difference, clamped
end