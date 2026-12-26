local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local ModelViewport = require(parent.ModelViewport)
local React = require(parent.React)

local AvatarPreviewFocus = require(script.Parent.AvatarPreviewFocus)
local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local InventoryPagesData = require(AvatarWorkshop.Constants.InventoryPagesData)

local v = { kind = "model" }
local function getBodyParts(instance)
	local parts = {}
	for _, part in instance:GetChildren() do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			table.insert(parts, part)
		end
	end
	return parts
end

local function resolveFocus(pageData, p, instance)
	local focusType = pageData and pageData.focusType

	local parts
	if focusType then
		parts = AvatarPreviewFocus.getFocusParts(instance, p.rigType, focusType)
	else
		parts = getBodyParts(instance)
	end
	local partsBounds = ModelViewport.getPartsBounds(parts)
	if not partsBounds then
		return v
	end
	return {
		kind = "box",
		cframe = partsBounds.cframe,
		size = partsBounds.size,
		padding = if pageData then pageData.focusPadding else nil,
	}
end

local function getBodySignature(p): string -- 1 equivalent call inferred from this helper
	local humanoidDescription = p.humanoidDescription
	return string.format(
		"%s|%d|%d|%d|%d|%d|%d|%f|%f|%f|%f|%f|%f",
		tostring(p.rigType),
		humanoidDescription.Head,
		humanoidDescription.Torso,
		humanoidDescription.LeftArm,
		humanoidDescription.RightArm,
		humanoidDescription.LeftLeg,
		humanoidDescription.RightLeg,
		humanoidDescription.HeightScale,
		humanoidDescription.WidthScale,
		humanoidDescription.DepthScale,
		humanoidDescription.HeadScale,
		humanoidDescription.BodyTypeScale,
		humanoidDescription.ProportionScale
	)
end

local function useAvatarPreviewFocus(pageData, p, instance)
	local ref = React.useRef(nil)

	if not instance then
		ref.current = nil
		return v
	end
	local bodySignature = getBodySignature(p) -- inferred equivalent call
	local current = ref.current
	if not current or current.pageData ~= pageData or current.bodySignature ~= bodySignature then
		ref.current = {
			pageData = pageData,
			bodySignature = bodySignature,
			focus = resolveFocus(pageData, p, instance),
		}
	end
	return ref.current.focus
end

return useAvatarPreviewFocus