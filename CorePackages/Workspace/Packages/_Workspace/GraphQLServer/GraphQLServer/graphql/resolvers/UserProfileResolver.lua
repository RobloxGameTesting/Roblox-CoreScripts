local GraphQLServer = script:FindFirstAncestor("GraphQLServer")
local parent = GraphQLServer.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local GraphQLError = require(GraphQLServer.Parent.GraphQL).GraphQLError
local formatUserProfileFields = require(GraphQLServer.graphql.utils.formatUserProfileFields)
local generatedTypes = require(script.Parent.Parent.generatedTypes)
local FFlagUserProfileBetterErrors = require(GraphQLServer.Flags.FFlagUserProfileBetterErrors)

return {
	UserProfile = {
		id = function(p): string
			return tostring(p.userId)
		end,
		displayName = function()
			return GraphQLError.new(
				"The displayName field is not available on the UserProfile implementation of User, please use the names field instead"
			)
		end,
	},
	Query = {
		userProfiles = function(_, userId, data, p)
			local result = formatUserProfileFields(p, data.collectSubFieldsImpl)
			local loader = data.dataLoaders.userProfiles:getLoader(data.fetchImpl, result)

			return loader:loadMany(userId.userIds)
				:andThen(function(options)
					return options or {}
				end)
				:catch(function(err)
					if FFlagUserProfileBetterErrors then
						return err
					end
					return {}
				end)
		end,
	},
}