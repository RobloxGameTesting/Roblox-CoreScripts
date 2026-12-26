local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local SearchBarView = require(script.Parent.SearchBarView)

local function useSearchBarViewModel(props)
	local clear = props.clear
	local onDismiss = props.onDismiss
	local setQuery = props.setQuery
	local onFocusGained = props.onFocusGained
	local onFocusLost = props.onFocusLost
	local shouldFocus = props.shouldFocus
	local ref = React.useRef(nil)

	local ref2 = React.useRef(false)

	React.useEffect(function()
		if shouldFocus and ref.current then
			ref.current.focus()
		end
	end, { shouldFocus })

	local onFocusGained2 = React.useCallback(function()
		ref2.current = true
		if onFocusGained then
			onFocusGained()
		end
	end, { onFocusGained })

	local onFocusLost2 = React.useCallback(function(p)
		ref2.current = false
		if onFocusLost then
			onFocusLost(p)
		end
	end, { onFocusLost })

	local onChanged = React.useCallback(function(query: string)
		if query == "" then
			clear()
			if not ref2.current and onDismiss then
				onDismiss()
			end
		else
			setQuery(query)
		end
	end, { clear, onDismiss, setQuery })

	return {
		LayoutOrder = props.LayoutOrder,
		onChanged = onChanged,
		onFocusGained = onFocusGained2,
		onFocusLost = onFocusLost2,
		placeholder = props.placeholder,
		query = props.query,
		textInputRef = ref,
	}
end

return useSearchBarViewModel