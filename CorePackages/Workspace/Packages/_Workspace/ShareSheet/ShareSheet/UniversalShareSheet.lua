local createUniversalShareSheetStore = require(script.Parent.Stores.createUniversalShareSheetStore)
local GetUniversalShareSheetStore = require(script.Parent.Stores.GetUniversalShareSheetStore)
local RecipientSource = require(script.Parent.Recipients.RecipientSource)

local function show(expected)
	GetUniversalShareSheetStore().show(expected)
end

local function hide()
	GetUniversalShareSheetStore().hide()
end

return {
	RecipientSource = RecipientSource.RecipientSource,
	show = show,
	hide = hide,
}