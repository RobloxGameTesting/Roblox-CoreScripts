local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local sendrPostStatusToast = require(script.Parent.sendrPostStatusToast)

local function PostStatusToastEventReceiver()
	React.useEffect(function()
		return sendrPostStatusToast.listen(function(data)
			if not sendrPostStatusToast.isFailure(data) then
				sendrPostStatusToast.dismiss(data)
			end
		end)
	end, {})
	return nil
end

return PostStatusToastEventReceiver