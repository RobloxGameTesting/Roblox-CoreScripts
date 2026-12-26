local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local React = require(parent.React)
local SlotBasedEditorContext = require(script.Parent.SlotBasedEditorContext)

local function useSlotBasedEditorContext()
	local slotBasedEditor = React.useContext(SlotBasedEditorContext)
	return slotBasedEditor
end

return useSlotBasedEditorContext