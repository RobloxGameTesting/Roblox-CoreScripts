local parent = script:FindFirstAncestor("ApolloLocalState").Parent
local GetFFlagEnableMergeOmniFeedSorts = require(script.Parent.Parent.Flags).GetFFlagEnableMergeOmniFeedSorts
local ApolloClient = require(parent.ApolloClient)

local makeMergeOverlappingArraysPolicy = require(script.Parent.utils.makeMergeOverlappingArraysPolicy)
local makeDefaultReadPolicy = require(script.Parent.utils.makeDefaultReadPolicy)

return {
	fields = {
		topicLayoutData = { read = makeDefaultReadPolicy({}) },
		recommendations = {
			read = makeDefaultReadPolicy({}),
			merge = if GetFFlagEnableMergeOmniFeedSorts() then makeMergeOverlappingArraysPolicy("contentId") else nil,
		},
		experiences = {},
		hasMoreRows = {},
	},
}