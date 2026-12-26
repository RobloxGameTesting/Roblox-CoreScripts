-- 10 of 11 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local MutationData2 = {}

local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local LuauPolyfill = require(parent.LuauPolyfill)

local Boolean, Object = LuauPolyfill.Boolean, LuauPolyfill.Object

local equal = require(Package.jsutils.equal)
local DocumentType = require(script.Parent.Parent.parser).DocumentType
local packageErrors = require(Package.errors)
local ApolloError = packageErrors.ApolloError

local types = require(script.Parent.Parent.types.types)

local OperationData2 = require(script.Parent.OperationData)
local OperationData = OperationData2.OperationData

local core = require(Package.core)

local mergeOptions = core.mergeOptions

local core2 = require(Package.link.core)

local MutationData = setmetatable({}, { __index = OperationData })
MutationData.__index = MutationData

function MutationData.new(ref)
	local self = OperationData.new(ref.options, ref.context)
	function self.runMutation(mutationFunctionOptions)
		if mutationFunctionOptions == nil then
			mutationFunctionOptions = {}
		end
		self:onMutationStart()
		local mutationId = self:generateNewMutationId()

		return self:mutate(mutationFunctionOptions)
			:andThen(function(response)
				self:onMutationCompleted(response, mutationId)
				return response
			end)
			:catch(function(error_)
				local ref_ = self:getOptions()
				local onError = ref_.onError
				self:onMutationError(error_, mutationId)
				if Boolean.toJSBoolean(onError) then
					onError(ref_, error_)
					return {
						data = nil,
						errors = error_,
					}
				end
				error(error_)
			end)
	end

	self:verifyDocumentType(ref.options.mutation, DocumentType.Mutation)
	self.result = ref.result
	self.setResult = ref.setResult
	self.mostRecentMutationId = 0
	return setmetatable(self, MutationData)
end

function MutationData:execute(result)
	self.isMounted = true
	self:verifyDocumentType(self:getOptions().mutation, DocumentType.Mutation)
	return { self.runMutation, Object.assign({}, result, { client = self:refreshClient().client }) }
end

function MutationData:afterExecute()
	self.isMounted = true
	return function(...)
		return self:unmount(...)
	end
end

function MutationData:cleanup() end

function MutationData:mutate(options)
	return self:refreshClient().client:mutate(mergeOptions(self:getOptions(), options))
end

function MutationData:onMutationStart()
	if not self.result.loading and not self:getOptions().ignoreResults then
		self:updateResult({ loading = true, error = nil, data = nil, called = true })
	end
end

function MutationData:onMutationCompleted(response, mutationId: number)
	local options = self:getOptions()
	local onCompleted, ignoreResults = options.onCompleted, options.ignoreResults

	local data, errors = response.data, response.errors

	local error_ = if errors and #errors > 0 then ApolloError.new({ graphQLErrors = errors }) else nil

	local function callOncomplete() -- 1 equivalent call inferred from this helper
		if Boolean.toJSBoolean(onCompleted) then
			return onCompleted(data)
		end
		return nil
	end

	if self:isMostRecentMutation(mutationId) and not ignoreResults then
		self:updateResult({
			called = true,
			loading = false,
			data = data,
			error = error_,
		})
	end
	callOncomplete() -- inferred equivalent call
end

function MutationData:onMutationError(error_, mutationId: number)
	if self:isMostRecentMutation(mutationId) then
		self:updateResult({
			loading = false,
			error = error_,
			data = nil,
			called = true,
		})
	end
end

function MutationData:generateNewMutationId()
	self.mostRecentMutationId += 1
	return self.mostRecentMutationId
end

function MutationData:isMostRecentMutation(mutationId: number): boolean
	return self.mostRecentMutationId == mutationId
end

function MutationData:updateResult(result)
	if self.isMounted and (not self.previousResult or not equal(self.previousResult, result)) then
		self:setResult(result)
		self.previousResult = result
		return result
	end
	return nil
end

MutationData2.MutationData = MutationData

return MutationData2