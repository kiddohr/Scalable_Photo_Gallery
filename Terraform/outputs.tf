output "vpc_id" {
  value = aws_vpc.gallery_vpc.id
}

output "public_subnets" {
  value = aws_subnet.gallery_publicsubnet[*].id
}

output "private_subnets" {
  value = aws_subnet.gallery_privatesubnet[*].id
}

output "rds_endpoint" {
  value = aws_db_instance.mysql.endpoint
}

output "cloudfront_url" {
  value = aws_cloudfront_distribution.cdn.domain_name
}