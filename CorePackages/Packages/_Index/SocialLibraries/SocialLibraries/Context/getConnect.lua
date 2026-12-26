local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local Roact = dependencies.Roact
local llama = dependencies.llama

return function(p)
	return function(callback)
		return function(p2)
			local extended = Roact.Component:extend("Connected-" .. tostring(p2))

			function extended:render()
				return Roact.createElement(p.Consumer, {
					render = function(p)
						return Roact.createElement(p2, llama.Dictionary.join(self.props, callback(p)))
					end,
				})
			end

			return extended
		end
	end
end