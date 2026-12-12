class Main inherits IO {
  value:Int <- 0;
  saved:Object;
  main():Object {{
    while value < 200 loop {
      saved <- new IO;
      value <- value + 1;
    } pool;
    out_string(saved.type_name()).out_int(value).out_string("\n");
  }};
};
