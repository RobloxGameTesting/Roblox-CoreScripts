local AccountUpgrade = script:FindFirstAncestor("AccountUpgrade")
local parent = AccountUpgrade.Parent

local React = require(parent.React)

local BirthdaySheetView = require(script.Parent.BirthdaySheetView)
local useBirthdaySheetViewModel = require(script.Parent.useBirthdaySheetViewModel)

local function OpenSheet(p)
	local birthdaySheetViewModel = useBirthdaySheetViewModel(p)
	return React.createElement(BirthdaySheetView, birthdaySheetViewModel)
end

local function BirthdaySheet(props)
	if not props.isOpen then
		return nil
	end

	return React.createElement(OpenSheet, props)
end

return BirthdaySheet