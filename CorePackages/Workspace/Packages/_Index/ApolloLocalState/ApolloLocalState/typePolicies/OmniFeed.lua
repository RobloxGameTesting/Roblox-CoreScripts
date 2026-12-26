local makeDefaultReadPolicy = require(script.Parent.utils.makeDefaultReadPolicy)

local GetFFlagEnableMergeOmniFeedSorts = require(script.Parent.Parent.Flags).GetFFlagEnableMergeOmniFeedSorts

local makeMergeOverlappingArraysPolicy = require(script.Parent.utils.makeMergeOverlappingArraysPolicy)

return {
	keyFields = { "pageType" },
	fields = {
		sorts = {
			merge = if GetFFlagEnableMergeOmniFeedSorts() then makeMergeOverlappingArraysPolicy("topicId") else nil,
		},
		nextPageToken = { read = makeDefaultReadPolicy("") },
		globalLayoutData = { read = makeDefaultReadPolicy({}) },
	},
}