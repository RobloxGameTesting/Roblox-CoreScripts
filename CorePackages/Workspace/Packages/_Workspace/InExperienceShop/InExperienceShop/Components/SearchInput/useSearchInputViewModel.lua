local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent
local React = require(parent.React)

local SearchInputView = require(script.Parent.SearchInputView)

local function useSearchInputViewModel(data)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(false)

	React.useEffect(function()
		if ref.current then
			ref.current:CaptureFocus()
		end
	end, {})

	local ref3 = React.useRef(data.onTextChanged)
	ref3.current = data.onTextChanged

	local onTextChanged = React.useCallback(function(guiObject)
		if not ref2.current then
			ref3.current(guiObject.Text)
		end
	end, {})

	local onFocusLost = React.useCallback(function(guiObject, flag: boolean)
		if flag then
			data.onSearchSubmit(guiObject.Text or "")
		end
	end, { data.onSearchSubmit })

	local onBack = React.useCallback(function()
		ref2.current = true
		if ref.current then
			ref.current:ReleaseFocus()
		end

		task.defer(data.onBack)
	end, { data.onBack })

	local onClear = React.useCallback(function()
		data.onTextChanged("")
		if ref.current then
			ref.current:CaptureFocus()
		end
	end, { data.onTextChanged })

	return {
		onBack = onBack,
		onClear = onClear,
		onTextChanged = onTextChanged,
		onFocusLost = onFocusLost,
		text = data.text,
		textBoxRef = ref,
	}
end

return useSearchInputViewModel