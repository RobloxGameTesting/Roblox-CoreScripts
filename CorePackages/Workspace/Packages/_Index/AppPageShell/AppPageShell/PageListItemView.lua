local AppPageShell = script:FindFirstAncestor("AppPageShell")
local parent = AppPageShell.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local PageTypes = require(AppPageShell.PageTypes)

local View = Foundation.View

local function useHostZIndex(ref, zIndex: number?) -- 1 equivalent call inferred from this helper
	React.useLayoutEffect(function()
		local current = ref.current
		if zIndex == nil or current == nil then
			return nil
		end
		local parent
		local zIndexChangedConnection
		local function follow()
			local currentParent = current.Parent
			if currentParent == parent then
				return
			end
			if zIndexChangedConnection then
				zIndexChangedConnection:Disconnect()
				zIndexChangedConnection = nil
			end
			parent = if currentParent ~= nil and currentParent:IsA("GuiObject") then currentParent else nil
			local currentParent2 = parent
			if currentParent2 == nil then
				return
			end
			currentParent2.ZIndex = zIndex
			zIndexChangedConnection = currentParent2:GetPropertyChangedSignal("ZIndex"):Connect(function()
				if currentParent2.ZIndex == 1 then
					currentParent2.ZIndex = zIndex
				end
			end)
		end
		follow()
		local ancestryChangedConnection = current.AncestryChanged:Connect(follow)
		return function()
			ancestryChangedConnection:Disconnect()
			if zIndexChangedConnection then
				zIndexChangedConnection:Disconnect()
			end
		end
	end, { ref, zIndex })
end

local function PageListItemView(props)
	local ref = React.useRef(nil)
	useHostZIndex(ref, props.zIndex) -- inferred equivalent call

	local paddingTop = props.paddingTop
	local padding = React.useMemo(function()
		return if paddingTop ~= nil and paddingTop > 0 then table.freeze({ top = UDim.new(0, paddingTop) }) else nil
	end, { paddingTop })

	return React.createElement(View, {
		tag = "size-full-0 auto-y",
		padding = padding,
		ref = ref,
	}, {
		Content = React.createElement(View, {
			tag = `size-full-0 auto-y {props.tag or ""}`,
		}, { [props.itemKey] = props.render() }),
	})
end

return React.memo(PageListItemView)