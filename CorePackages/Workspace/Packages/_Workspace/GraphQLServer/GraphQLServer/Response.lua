local GraphQLServer = script:FindFirstAncestor("GraphQLServer")
local parent = GraphQLServer.Parent
local Promise = require(parent.Promise)
local LuauPolyfill = require(parent.LuauPolyfill)
local Error = LuauPolyfill.Error

local stringify = require(parent.GraphQL).stringify

local Response = {}
Response.__index = Response

function Response.new(body)
	local self = { body = body }
	setmetatable(self, Response)
	return self
end

function Response:text()
	return Promise.new(function(resolve, reject)
		local success, result = pcall(function()
			if self.body.errors then
				for k, err in self.body.errors do
					if type(err) == "table" and err.name == "GraphQLError" then
						self.body.errors[k] = {
							message = err.message,
							locations = err.locations,
							extensions = err.extensions,
							path = err.path,
						}
					end
				end
			end

			return stringify(self.body)
		end)
		if success then
			resolve(result)
		else
			reject(Error.new(result))
		end
	end)
end

return Response