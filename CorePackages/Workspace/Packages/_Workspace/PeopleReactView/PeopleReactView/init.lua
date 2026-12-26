local PeopleReactView = require(script.PeopleReactView)
local Constants = require(script.Constants)
local SideSheetFocusContext = require(script.SideSheetFocusContext)
local PeoplePagePlaceholder = require(script.Components.PeoplePagePlaceholder)

return {
	PeopleReactView = PeopleReactView,
	Constants = Constants,
	SideSheetFocusContext = SideSheetFocusContext,
	PeoplePagePlaceholder = PeoplePagePlaceholder,
	["jest.config"] = script["jest.config"],
}