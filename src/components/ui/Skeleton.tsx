import React from "react";

interface SkeletonProps {
  className?: string;
  width?: number | string;
  height?: number | string;
  rounded?: string;
  style?: React.CSSProperties;
}

export function Skeleton({
  className = "",
  width = "100%",
  height = 24,
  rounded = "rounded-sm",
  style = {},
}: SkeletonProps) {
  return (
    <div
      className={`animate-pulse bg-muted ${rounded} ${className}`}
      style={{ width, height, ...style }}
    />
  );
} 