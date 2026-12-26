local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local ViewRecycler = require(parent.ViewRecycler)

local CommentRowTypes = require(script.Parent.Parent.Rows.CommentRowTypes)
local createCommentsListRevealTracker = require(script.Parent.createCommentsListRevealTracker)

local function useCommentsListReveal(layout, current, current2)
	local ref = React.useRef(current)
	ref.current = current
	local ref2 = React.useRef(current2)
	ref2.current = current2

	local result = React.useState(function()
		return createCommentsListRevealTracker({
			layout = layout,
			getItemKey = function(key: number)
				local entry = ref.current[key]
				return if entry ~= nil then entry.key else nil
			end,
			onReady = function()
				local current = ref2.current
				if current ~= nil then
					current()
				end
			end,
		})
	end)

	React.useEffect(function()
		local thread = task.delay(1, result.reveal)
		return function()
			result.destroy()
			pcall(task.cancel, thread)
		end
	end, { result })

	return result
end

return useCommentsListReveal