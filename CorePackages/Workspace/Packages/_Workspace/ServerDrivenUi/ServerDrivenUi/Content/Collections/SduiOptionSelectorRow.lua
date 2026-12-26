local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local FFlagSduiOptionSelectorFeed = require(parent.SharedFlags).FFlagSduiOptionSelectorFeed
local OptionSelectorFeedContext = require(script.Parent.OptionSelectorFeedContext)
local useOptionSelectorRow = require(script.Parent.useOptionSelectorRow)

local function SduiOptionSelectorRow(p)
	local optionSelectorFeed = if FFlagSduiOptionSelectorFeed then React.useContext(OptionSelectorFeedContext) else nil
	local optionSelectorRow = useOptionSelectorRow(p, optionSelectorFeed)
	return optionSelectorRow
end

return React.memo(SduiOptionSelectorRow)