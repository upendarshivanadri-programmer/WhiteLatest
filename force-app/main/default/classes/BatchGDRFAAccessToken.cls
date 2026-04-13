global class BatchGDRFAAccessToken implements Database.Batchable<sObject>, Database.AllowsCallouts, Schedulable {
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'Select id,MasterLabel,DeveloperName,tokenvalue__c from GDRFAAPITOKEN__mdt';
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List <GDRFAAPITOKEN__mdt> scope) {
       try{ HttpRequest req = New HttpRequest(); req.setHeader('Content-Type', 'application/json'); req.setHeader('Cache-Control', 'no-cache'); req.setHeader('grant_type', 'password'); req.setHeader('Apikey',gU.csStr('GDRFAAPIKey')); String headerUNPW=gU.csStr('GDRFAUsr')+':'+gU.csStr('GDRFAPwd'); String authorizationHeader ='Basic '+ EncodingUtil.base64Encode(Blob.valueOf(headerUNPW)); system.debug(authorizationHeader); req.setHeader('Authorization', authorizationHeader); req.setTimeout(120000); req.setMethod('POST'); req.setBody('{ "loginType": "establishment", "password": "'+gU.csStr('GDRFALogPwd')+'", "grant_type": "password", "username": "'+gU.csStr('GDRFALogUsr')+'", "scope": "webapiscope acctokenref profile email" } '); String endpointUrl = gU.csStr('GDRFAAPI')+'/scintegration/establishment/login'; req.setEndpoint(endpointUrl); Http http = New Http(); system.debug('grant_type set to:' + req.getHeader('grant_type')); HTTPResponse res = http.send(req); system.debug('res'+res.getBody()); String resStr = res.getBody(); grqwsGDRFA obj = (grqwsGDRFA)Json.deserialize(resStr, grqwsGDRFA.class); GDRFAAPITOKEN__mdt accTokenObj = new GDRFAAPITOKEN__mdt(MasterLabel='APITOKEN',DeveloperName='APITOKEN',tokenvalue__c=obj.access_token); gmdU.upsertMetadata(accTokenObj); } catch (Exception ex) { System.debug('#Exception : ' + ex.getMessage() + ' ' + ex.getLineNumber()); } 
    }
    
    global void finish(Database.BatchableContext BC) {}
    
    global void execute(SchedulableContext SC) {database.executebatch(new BatchGDRFAAccessToken());}
}