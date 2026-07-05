local cache = {}
cache.hash = {}
cache.validModels = {}


function getHash(str)
    local hash = cache.hash[str]

    if not hash then
        hash = joaat(str)
        cache.hash[str] = hash
    end

    return hash
end


function isModelHashValid(hash)
    cache.validModels = cache.validModels or {}

    if not cache.validModels[hash] then
        cache.validModels[hash] = IsModelValid(hash) or IsModelInCdimage(hash)
    end

    return cache.validModels[hash]
end