local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local TextInput = Foundation.TextInput
local IconName = Foundation.Enums.IconName

local function SearchBar(props)
	local text, setText = React.useState("")
	local ref = React.useRef(nil)

	local callback = React.useCallback(function()
		if ref.current then
			task.cancel(ref.current)
			ref.current = nil
		end
	end, {})

	local onChanged = React.useCallback(function(p: string)
		setText(p)
		callback()

		ref.current = task.delay(0.4, function()
			if props.onTextChanged then
				props.onTextChanged(p)
			end
		end)
	end, { props.onTextChanged, callback })

	React.useEffect(function()
		return callback
	end, {})

	local onActivated = React.useCallback(function()
		callback()
		setText("")
		if props.onTextChanged then
			props.onTextChanged("")
		end
	end, { props.onTextChanged, callback })

	return React.createElement(TextInput, {
		testId = FFlagLuaAppAddTestIdsForArrow and "--communities-list-input-search" or nil,
		label = "",
		text = text,
		width = UDim.new(1, 0),
		placeholder = props.placeholderText or "",
		leadingIcon = "icons/common/search",
		onChanged = onChanged,
		iconTrailing = if text ~= ""
			then {
				name = IconName.CircleX,
				onActivated = onActivated,
			}
			else nil,
	})
end

return SearchBar