provider "aws" {
  region = "us-east-1"  
}

module "bedrock_kb" {
  source = "../modules/bedrock_kb" 

  knowledge_base_name        = "my-bedrock-kb"
  knowledge_base_description = "Knowledge base connected to Aurora Serverless database"

  aurora_arn        = "arn:aws:rds:us-east-1:629843009214:cluster:eli-ai-project-db" #TODO Update with output from stack1
  aurora_db_name    = "postgres"
  aurora_endpoint   = "eli-ai-project-db.cluster-c2j222y6gdzk.us-east-1.rds.amazonaws.com" # TODO Update with output from stack1
  aurora_table_name = "bedrock_integration.documents"
  aurora_primary_key_field = "id"
  aurora_metadata_field = "metadata"
  aurora_text_field = "chunks"
  aurora_vector_field = "embedding"
  aurora_username   = "Eli_AI_DB"
  aurora_secret_arn = "arn:aws:secretsmanager:us-east-1:629843009214:secret:rds-db-credentials/cluster-Q2JQBD7TMWNOOIHUZQCREQ67FQ/Eli_AI_DB/1758539025676-NHfcR1" #TODO Update with output from stack1
  s3_bucket_arn = "arn:aws:s3:::eli093-bedrock-kb-629843009214" #TODO Update with output from stack1
}