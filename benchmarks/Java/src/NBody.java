/* The Computer Language Benchmarks Game
 * http://shootout.alioth.debian.org/
 *
 * Based on nbody.java and adapted based on the SOM version.
 */
import nbody.NBodySystem;

final class NBody extends Benchmark {

  @Override
  public boolean innerBenchmarkLoop(final int innerIterations) {
    NBodySystem system = new NBodySystem();
    for (int i = 0; i < innerIterations; i++) {
      system.advance(0.01);
    }

    return verifyResult(system.energy(), innerIterations);
  }

  private boolean verifyResult(final double result, final int innerIterations) {
    if (innerIterations == 1) {
      return result == -0.16907495402506745;
    }
    if (innerIterations == 1000) {
      return result == -0.169087605234606;
    }
    if (innerIterations == 2500) {
      return result == -0.16904494640912998;
    }
    if (innerIterations == 6000) {
      return result == -0.16906451438666262;
    }
    if (innerIterations == 15000) {
      return result == -0.169057006678299;
    }
    if (innerIterations == 40000) {
      return result == -0.16905240492390325;
    }
    if (innerIterations == 100000) {
      return result == -0.16907985939165887;
    }
    if (innerIterations == 250000) {
      return result == -0.1690859889909308;
    }
    if (innerIterations == 600000) {
      return result == -0.16909732952327347;
    }
    if (innerIterations == 1500000) {
      return result == -0.1690571525383204;
    }
    if (innerIterations == 4000000) {
      return result == -0.1690492626284344;
    }
    if (innerIterations == 10000000) {
      return result == -0.1690778416543499;
    }
    if (innerIterations == 16000000) {
      return result == -0.1690175726653723;
    }

    // Checkstyle: stop
    System.out.println("No verification result for " + innerIterations + " found");
    System.out.println("Result is: " + result);
    // Checkstyle: resume
    return false;
  }

  @Override
  public Object benchmark() {
    throw new RuntimeException("Should never be reached");
  }

  @Override
  public boolean verifyResult(final Object result) {
    throw new RuntimeException("Should never be reached");
  }
}
