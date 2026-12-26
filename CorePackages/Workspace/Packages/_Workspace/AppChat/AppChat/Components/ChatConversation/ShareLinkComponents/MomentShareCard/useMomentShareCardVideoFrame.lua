local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)

local sampleMomentShareCardVideoFrame = require(script.Parent.sampleMomentShareCardVideoFrame)

local function useMomentShareCardVideoFrame(p)
	local state, setState = React.useState(function()
		return nil
	end)

	React.useEffect(function()
		setState(nil)
		if p == nil then
			return
		end

		local flag = false
		task.spawn(function()
			local momentShareCardVideoFrame = sampleMomentShareCardVideoFrame(p)
			if not flag and momentShareCardVideoFrame ~= nil then
				setState(momentShareCardVideoFrame)
			end
		end)

		return function()
			flag = true
		end
	end, { p })

	return state
end

return useMomentShareCardVideoFrame