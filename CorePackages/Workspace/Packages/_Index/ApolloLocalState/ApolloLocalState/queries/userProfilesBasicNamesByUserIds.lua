local parent = script:FindFirstAncestor("ApolloLocalState").Parent
local gql = require(parent.ApolloClient).gql

return gql(require(script.Parent.schema.UserProfilesBasicNamesByUserIds))