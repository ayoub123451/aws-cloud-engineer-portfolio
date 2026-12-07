
resource "aws_cloudwatch_metric_alarm" "public_ec2_cpu" {
  alarm_name          = "public-ec2-high-cpu"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "Alert when public EC2 CPU reaches 80% for 10 minutes"

  dimensions = {
    InstanceId = aws_instance.public_ec2.id
  }

  alarm_actions = [aws_sns_topic.cloudwatch_alerts.arn]
}


resource "aws_cloudwatch_metric_alarm" "private_ec2_cpu" {
  alarm_name          = "private-ec2-high-cpu"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "Alert when private EC2 CPU reaches 80% for 10 minutes"

  dimensions = {
    InstanceId = aws_instance.private_ec2.id
  }

  alarm_actions = [aws_sns_topic.cloudwatch_alerts.arn]
}

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "cloud-engineer-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type = "metric"

        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/EC2", "CPUUtilization", "InstanceId", aws_instance.public_ec2.id],
            ["AWS/EC2", "CPUUtilization", "InstanceId", aws_instance.private_ec2.id]
          ]

          period = 300
          stat   = "Average"
          region = "eu-north-1"
          title  = "EC2 CPU Utilization"

        }
      }
    ]
  })
}


