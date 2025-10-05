from bedrock_utils import valid_prompt, query_knowledge_base, generate_response

q = "What is the warranty of machine X?"

print("valid_prompt:", valid_prompt(q))

docs = query_knowledge_base(q, kb_id="6Z2YNFVJXA")
print("documents found:", len(docs))

# generate_response may call bedrock runtime and cost money — only run when ready
# print("answer:", generate_response(q))
