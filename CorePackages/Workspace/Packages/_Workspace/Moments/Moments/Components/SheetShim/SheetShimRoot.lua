local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)

local SheetShimTypes = require(script.Parent.SheetShimTypes)
local getSheetStructure = require(script.Parent.getSheetStructure)
local useHiddenBackdrop = require(script.Parent.useHiddenBackdrop)
local useSheetContentInsets = require(script.Parent.useSheetContentInsets)

local useComposedRef = ReactUtils.useComposedRef

local function SheetShimRoot(props, p)
	local state, setState = React.useState(nil)
	local sheetStructure = React.useMemo(function()
		return if state ~= nil then getSheetStructure(state) else nil
	end, { state })
	local sheetContentInsets = useSheetContentInsets(sheetStructure, props.onContentInsetChanged)
	useHiddenBackdrop(sheetStructure, props.hideBackdrop == true)

	local onClose = props.onClose
	local onClose2 = React.useCallback(function()
		sheetContentInsets()
		onClose()
	end, { sheetContentInsets, onClose })
	local ref = useComposedRef(setState, p)

	local clone = table.clone(props)
	clone.onContentInsetChanged = nil
	clone.hideBackdrop = nil
	clone.onClose = onClose2
	clone.ref = ref
	return React.createElement(Foundation.Sheet.Root, clone)
end

return React.forwardRef(SheetShimRoot)