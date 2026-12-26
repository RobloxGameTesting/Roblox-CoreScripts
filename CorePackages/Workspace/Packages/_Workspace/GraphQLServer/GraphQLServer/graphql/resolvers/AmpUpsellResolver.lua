local GraphQLServer = script:FindFirstAncestor("GraphQLServer")

local AmpUpsellConnector = require(GraphQLServer.graphql.connectors.AmpUpsellConnector)

return {
	default = {
		UpsellFeatureAccessResponse = {
			featureAccess = function(node)
				return {
					featureName = node.featureName,
					access = node.access,
					recourse = node.recourse,
					recourses = node.recourses,
				}
			end,
		},

		Query = {
			getFeatureAccess = function(_, p, p2)
				return AmpUpsellConnector.getFeatureAccessFromFeatureNamesList(p.featureNames, p2.fetchImpl)
			end,
			getUpsellFeatureAccess = function(_, data, p)
				return AmpUpsellConnector.getUpsellFeatureAccessFromFeatureName(
					data.featureName,
					data.successfulActions,
					p.fetchImpl,
					data.nameSpace,
					data.extraParameters
				)
			end,
		},
	},
}