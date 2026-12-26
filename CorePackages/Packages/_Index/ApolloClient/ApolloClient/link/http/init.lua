local Http = {}

local parseAndCheckHttpResponse = require(script.parseAndCheckHttpResponse)
Http.parseAndCheckHttpResponse = parseAndCheckHttpResponse.parseAndCheckHttpResponse

local serializeFetchParameter = require(script.serializeFetchParameter)
Http.serializeFetchParameter = serializeFetchParameter.serializeFetchParameter

local selectHttpOptionsAndBody = require(script.selectHttpOptionsAndBody)

Http.fallbackHttpConfig = selectHttpOptionsAndBody.fallbackHttpConfig
Http.selectHttpOptionsAndBody = selectHttpOptionsAndBody.selectHttpOptionsAndBody

Http.checkFetcher = require(script.checkFetcher).checkFetcher
Http.createSignalIfSupported = require(script.createSignalIfSupported).createSignalIfSupported
Http.selectURI = require(script.selectURI).selectURI
Http.createHttpLink = require(script.createHttpLink).createHttpLink
local HttpLink = require(script.HttpLink)
Http.HttpLink = HttpLink.HttpLink

Http.rewriteURIForGET = require(script.rewriteURIForGET).rewriteURIForGET

return Http