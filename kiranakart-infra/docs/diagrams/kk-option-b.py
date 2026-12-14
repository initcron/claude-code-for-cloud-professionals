from diagrams import Diagram, Cluster
from diagrams.aws.compute import Fargate
from diagrams.aws.database import Aurora
from diagrams.aws.integration import SQS
from diagrams.aws.network import ALB

with Diagram("KiranaKart option B", show=False, filename="kk-option-b"):
    lb = ALB("checkout ALB")
    with Cluster("ECS on Fargate"):
        web = Fargate("kk-core web")
        worker = Fargate("kk-core worker")
    queue = SQS("order events")
    db = Aurora("orders (Aurora MySQL)")
    lb >> web >> db
    web >> queue >> worker >> db
