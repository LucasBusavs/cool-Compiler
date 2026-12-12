class Main inherits IO {
  test(b:Bool):SELF_TYPE { out_int(if b then 1 else 0 fi) };
  main():Object {
    let a:Object, b:Object, c:Object <- new IO, d:Object <- 1+1, e:Object <- 2 in {
      test(a=b).test(a=c).test(c=c).test(c=c.copy());
      test(d=e).test(true=(not false)).test("x".concat("y")="xy");
      test(isvoid (while false loop 1 pool)).out_string("\n");
    }
  };
};
