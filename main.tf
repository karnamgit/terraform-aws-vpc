locals {
  public_zones = sort(keys(var.public_subnet_cidrs))

  nat_gateway_zones = var.enable_nat_gateway && length(var.private_subnet_cidrs) > 0 && length(local.public_zones) > 0 ? (
    var.single_nat_gateway ? slice(local.public_zones, 0, 1) : local.public_zones
  ) : []

  nat_gateway_index_by_zone = {
    for index, zone in local.nat_gateway_zones : zone => index
  }

  private_nat_routes = length(local.nat_gateway_zones) > 0 ? var.private_subnet_cidrs : {}
}

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = var.enable_dns_support
  enable_dns_hostnames = var.enable_dns_hostnames

  tags = merge(var.tags, {
    Name = var.name
  })

  lifecycle {
    precondition {
      condition = !var.enable_nat_gateway || (
        length(var.public_subnet_cidrs) > 0 && length(var.private_subnet_cidrs) > 0
      )
      error_message = "enable_nat_gateway requires at least one public and one private subnet."
    }
  }
}

resource "aws_internet_gateway" "this" {
  count  = length(var.public_subnet_cidrs) > 0 ? 1 : 0
  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name}-igw"
  })
}

resource "aws_subnet" "public" {
  for_each = var.public_subnet_cidrs

  vpc_id                  = aws_vpc.this.id
  availability_zone       = each.key
  cidr_block              = each.value
  map_public_ip_on_launch = true

  tags = merge(var.tags, {
    Name = "${var.name}-public-${each.key}"
    Tier = "public"
  })
}

resource "aws_route_table" "public" {
  for_each = var.public_subnet_cidrs

  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name}-public-${each.key}"
    Tier = "public"
  })
}

resource "aws_route" "public_internet" {
  for_each = var.public_subnet_cidrs

  route_table_id         = aws_route_table.public[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this[0].id
}

resource "aws_route_table_association" "public" {
  for_each = var.public_subnet_cidrs

  subnet_id      = aws_subnet.public[each.key].id
  route_table_id = aws_route_table.public[each.key].id
}

resource "aws_subnet" "private" {
  for_each = var.private_subnet_cidrs

  vpc_id            = aws_vpc.this.id
  availability_zone = each.key
  cidr_block        = each.value

  tags = merge(var.tags, {
    Name = "${var.name}-private-${each.key}"
    Tier = "private"
  })
}

resource "aws_route_table" "private" {
  for_each = var.private_subnet_cidrs

  vpc_id = aws_vpc.this.id

  tags = merge(var.tags, {
    Name = "${var.name}-private-${each.key}"
    Tier = "private"
  })
}

resource "aws_route" "private_nat" {
  for_each = local.private_nat_routes

  route_table_id         = aws_route_table.private[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id = aws_nat_gateway.this[
    var.single_nat_gateway ? 0 : lookup(local.nat_gateway_index_by_zone, each.key, 0)
  ].id
}

resource "aws_route_table_association" "private" {
  for_each = var.private_subnet_cidrs

  subnet_id      = aws_subnet.private[each.key].id
  route_table_id = aws_route_table.private[each.key].id
}

resource "aws_eip" "nat" {
  count  = length(local.nat_gateway_zones)
  domain = "vpc"

  tags = merge(var.tags, {
    Name = "${var.name}-nat-${local.nat_gateway_zones[count.index]}"
  })
}

resource "aws_nat_gateway" "this" {
  count = length(local.nat_gateway_zones)

  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[local.nat_gateway_zones[count.index]].id

  depends_on = [aws_internet_gateway.this]

  tags = merge(var.tags, {
    Name = "${var.name}-nat-${local.nat_gateway_zones[count.index]}"
  })
}