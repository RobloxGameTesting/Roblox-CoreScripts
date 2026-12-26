local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local React = require(parent.React)

local udim = UDim.new(0, 0)

local function ensureUIPadding(parent): Instance? -- 1 equivalent call inferred from this helper
	local uiPadding = parent:FindFirstChildOfClass("UIPadding")
	if uiPadding then
		return uiPadding
	end
	local uiPadding2 = Instance.new("UIPadding")
	uiPadding2.Parent = parent
	return uiPadding2
end

local function isZeroed(uiPadding): boolean -- 1 equivalent call inferred from this helper
	return uiPadding.PaddingTop == udim
		and uiPadding.PaddingBottom == udim
		and uiPadding.PaddingLeft == udim
		and uiPadding.PaddingRight == udim
end

local function relocateBoxPadding(instance)
	local uiPadding = instance:FindFirstChildOfClass("UIPadding")
	if uiPadding == nil then
		return
	elseif isZeroed(uiPadding) then -- inferred equivalent call
		return
	end
	local parent = instance.Parent
	if parent == nil or not parent:IsA("GuiObject") then
		return
	end
	local uiPadding2 = ensureUIPadding(parent) -- inferred equivalent call
	uiPadding2.PaddingTop = uiPadding.PaddingTop
	uiPadding2.PaddingBottom = uiPadding.PaddingBottom
	uiPadding2.PaddingLeft = uiPadding.PaddingLeft
	uiPadding2.PaddingRight = uiPadding.PaddingRight

	uiPadding.PaddingTop = udim
	uiPadding.PaddingBottom = udim
	uiPadding.PaddingLeft = udim
	uiPadding.PaddingRight = udim
end

local function tryRelocate(descendant)
	local v
	if descendant:IsA("TextBox") then
		v = descendant
	elseif descendant:IsA("UIPadding") then
		local parent = descendant.Parent
		if parent and parent:IsA("TextBox") then
			v = parent
		end
	end
	if v ~= nil and (v.Name == "TextBox" or v.Name == "MobileTextBox") then
		relocateBoxPadding(v)
	end
end

local function useComposerParentTextPadding(flag: boolean)
	local ref = React.useRef(nil)

	return React.useCallback(function(instance)
		if ref.current ~= nil then
			ref.current:Disconnect()
			ref.current = nil
		end

		if instance == nil or not flag then
			return
		end

		for _, descendant in instance:GetDescendants() do
			tryRelocate(descendant)
		end
		ref.current = instance.DescendantAdded:Connect(tryRelocate)
	end, { flag })
end

return useComposerParentTextPadding