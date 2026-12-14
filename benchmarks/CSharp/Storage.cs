namespace Benchmarks;

internal sealed class Storage : Benchmark
{
  private int _count;
  private int _leafSum;

  public override object Execute()
  {
    Random random = new();
    _count = 0;
    _leafSum = 0;
    BuildTreeDepth(7, random);
    return _leafSum;
  }

  private object BuildTreeDepth(int depth, Random random)
  {
    _count++;
    if (depth == 1)
    {
      object[] leaf = new object[random.Next() % 10 + 1];
      _leafSum += leaf.Length;
      return leaf;
    }

    object[] arr = new object[4];
    for (int i = 0; i < 4; i++)
    {
      arr[i] = BuildTreeDepth(depth - 1, random);
    }

    return arr;
  }

  public override bool VerifyResult(object result) => (int)result == 22420 && _count == 5461;
}
