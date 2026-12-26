local PeopleReactView = script:FindFirstAncestor("PeopleReactView")

local Constants = require(PeopleReactView.Constants)

return function(x: number): boolean
	return x > 0 and math.round(x) < Constants.PEOPLEPAGE.STACKED_ROW_MAX_WINDOW_WIDTH
end