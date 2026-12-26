local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local React = dependencies.React

local getTextBoundsAsync = dependencies.Foundation.Utility.getTextBoundsAsync

return function(p: string, p2, p3: number, p4: number?)
	local state, setState = React.useState(nil)

	React.useEffect(function()
		local flag = false
		task.spawn(function()
			local textBoundsAsync = getTextBoundsAsync(p, p2, p3, p4)
			if textBoundsAsync and not flag then
				setState(textBoundsAsync)
			end
		end)

		return function()
			flag = true
		end
	end, { p, p2, p3, p4 })

	return state
end