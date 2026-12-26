local Package = script.Parent.Parent
local parent = Package.Parent

local LuauPolyfill = require(parent.LuauPolyfill)
local Error = LuauPolyfill.Error
local Map = LuauPolyfill.Map

local invariant = require(Package.jsutils.invariant).invariant

local GraphQLSchema = require(Package.type.schema).GraphQLSchema
local GraphQLString = require(Package.type.scalars).GraphQLString
local definition = require(Package.type.definition)
local GraphQLList = definition.GraphQLList
local GraphQLNonNull = definition.GraphQLNonNull
local GraphQLEnumType = definition.GraphQLEnumType
local GraphQLInterfaceType = definition.GraphQLInterfaceType
local GraphQLObjectType = definition.GraphQLObjectType

local starWarsData = require(script.Parent.starWarsData)
local getFriends = starWarsData.getFriends
local getHero = starWarsData.getHero
local getHuman = starWarsData.getHuman
local getDroid = starWarsData.getDroid

local graphQLInterfaceType
local graphQLObjectType
local graphQLObjectType2

local graphQLEnumType = GraphQLEnumType.new({
	name = "Episode",
	description = "One of the films in the Star Wars Trilogy",
	values = Map.new({
		{
			"NEW_HOPE",
			{ value = 4, description = "Released in 1977." },
		},
		{
			"EMPIRE",
			{ value = 5, description = "Released in 1980." },
		},
		{
			"JEDI",
			{
				value = 6,
				description = "Released in 1983.",
			},
		},
	}),
})

graphQLInterfaceType = GraphQLInterfaceType.new({
	name = "Character",
	description = "A character in the Star Wars Trilogy",
	fields = function()
		return Map.new({
			{
				"id",
				{
					type = GraphQLNonNull.new(GraphQLString),
					description = "The id of the character.",
				},
			},
			{
				"name",
				{
					type = GraphQLString,
					description = "The name of the character.",
				},
			},
			{
				"friends",
				{
					type = GraphQLList.new(graphQLInterfaceType),
					description = "The friends of the character, or an empty list if they have none.",
				},
			},
			{
				"appearsIn",
				{
					type = GraphQLList.new(graphQLEnumType),
					description = "Which movies they appear in.",
				},
			},
			{
				"secretBackstory",
				{
					type = GraphQLString,
					description = "All secrets about their past.",
				},
			},
		})
	end,
	resolveType = function(p)
		if p.type == "Human" then
			return graphQLObjectType.name
		elseif p.type == "Droid" then
			return graphQLObjectType2.name
		end

		assert(false)
	end,
})

graphQLObjectType = GraphQLObjectType.new({
	name = "Human",
	description = "A humanoid creature in the Star Wars universe.",
	fields = function()
		return Map.new({
			{
				"id",
				{
					type = GraphQLNonNull.new(GraphQLString),
					description = "The id of the human.",
				},
			},
			{
				"name",
				{
					type = GraphQLString,
					description = "The name of the human.",
				},
			},
			{
				"friends",
				{
					type = GraphQLList.new(graphQLInterfaceType),
					description = "The friends of the human, or an empty list if they have none.",
					resolve = function(p)
						return getFriends(p)
					end,
				},
			},
			{
				"appearsIn",
				{
					type = GraphQLList.new(graphQLEnumType),
					description = "Which movies they appear in.",
				},
			},
			{
				"homePlanet",
				{
					type = GraphQLString,
					description = "The home planet of the human, or null if unknown.",
				},
			},
			{
				"secretBackstory",
				{
					type = GraphQLString,
					description = "Where are they from and how they came to be who they are.",
					resolve = function()
						error(Error("secretBackstory is secret."))
					end,
				},
			},
		})
	end,
	interfaces = { graphQLInterfaceType },
})

graphQLObjectType2 = GraphQLObjectType.new({
	name = "Droid",
	description = "A mechanical creature in the Star Wars universe.",
	fields = function()
		return Map.new({
			{
				"id",
				{
					type = GraphQLNonNull.new(GraphQLString),
					description = "The id of the droid.",
				},
			},
			{
				"name",
				{
					type = GraphQLString,
					description = "The name of the droid.",
				},
			},
			{
				"friends",
				{
					type = GraphQLList.new(graphQLInterfaceType),
					description = "The friends of the droid, or an empty list if they have none.",
					resolve = function(p)
						return getFriends(p)
					end,
				},
			},
			{
				"appearsIn",
				{
					type = GraphQLList.new(graphQLEnumType),
					description = "Which movies they appear in.",
				},
			},
			{
				"secretBackstory",
				{
					type = GraphQLString,
					description = "Construction date and the name of the designer.",
					resolve = function()
						error(Error("secretBackstory is secret."))
					end,
				},
			},
			{
				"primaryFunction",
				{
					type = GraphQLString,
					description = "The primary function of the droid.",
				},
			},
		})
	end,
	interfaces = { graphQLInterfaceType },
})

local graphQLObjectType3 = GraphQLObjectType.new({
	name = "Query",
	fields = function()
		return Map.new({
			{
				"hero",
				{
					type = graphQLInterfaceType,
					args = {
						episode = {
							description = "If omitted, returns the hero of the whole saga. If provided, returns the hero of that particular episode.",
							type = graphQLEnumType,
						},
					},
					resolve = function(_, p)
						return getHero(p.episode)
					end,
				},
			},
			{
				"human",
				{
					type = graphQLObjectType,
					args = {
						id = {
							description = "id of the human",
							type = GraphQLNonNull.new(GraphQLString),
						},
					},
					resolve = function(_, p)
						return getHuman(p.id)
					end,
				},
			},
			{
				"droid",
				{
					type = graphQLObjectType2,
					args = {
						id = {
							description = "id of the droid",
							type = GraphQLNonNull.new(GraphQLString),
						},
					},
					resolve = function(_, p)
						return getDroid(p.id)
					end,
				},
			},
		})
	end,
})

return {
	StarWarsSchema = GraphQLSchema.new({
		query = graphQLObjectType3,
		types = { graphQLObjectType, graphQLObjectType2 },
	}),
}